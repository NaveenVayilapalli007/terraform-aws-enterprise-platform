#!/usr/bin/env bash
set -euo pipefail

# ==============================
# CONFIGURATION
# ==============================
AWS_REGION="us-east-1"
S3_BUCKET_NAME="terraform-enterprise-state-bucket"
DYNAMODB_TABLE_NAME="terraform-locks"
ENVIRONMENT="dev"          # dev | prod
ACTION="${1:-plan}"        # plan | apply | destroy
PLAN_FILE="tfplan"

# ==============================
# VALIDATE AWS CREDENTIALS
# ==============================
echo "🔍 Validating AWS credentials..."
aws sts get-caller-identity >/dev/null 2>&1 || {
  echo "❌ AWS credentials not configured"
  exit 1
}
echo "✅ AWS credentials verified"

# ==============================
# S3 BACKEND BUCKET
# ==============================
echo "🪣 Checking S3 bucket: $S3_BUCKET_NAME"

if aws s3api head-bucket --bucket "$S3_BUCKET_NAME" 2>/dev/null; then
  echo "✅ S3 bucket already exists"
else
  echo "🚀 Creating S3 bucket..."

  if [ "$AWS_REGION" = "us-east-1" ]; then
    aws s3api create-bucket --bucket "$S3_BUCKET_NAME"
  else
    aws s3api create-bucket \
      --bucket "$S3_BUCKET_NAME" \
      --region "$AWS_REGION" \
      --create-bucket-configuration LocationConstraint="$AWS_REGION"
  fi

  echo "🔐 Enabling versioning..."
  aws s3api put-bucket-versioning \
    --bucket "$S3_BUCKET_NAME" \
    --versioning-configuration Status=Enabled

  echo "🔒 Enabling encryption..."
  aws s3api put-bucket-encryption \
    --bucket "$S3_BUCKET_NAME" \
    --server-side-encryption-configuration '{
      "Rules": [{
        "ApplyServerSideEncryptionByDefault": {
          "SSEAlgorithm": "AES256"
        }
      }]
    }'

  echo "✅ S3 bucket created and secured"
fi

# ==============================
# DYNAMODB LOCK TABLE
# ==============================
echo "🧾 Checking DynamoDB table: $DYNAMODB_TABLE_NAME"

if aws dynamodb describe-table \
  --table-name "$DYNAMODB_TABLE_NAME" \
  --region "$AWS_REGION" >/dev/null 2>&1; then
  echo "✅ DynamoDB table already exists"
else
  echo "🚀 Creating DynamoDB table..."
  aws dynamodb create-table \
    --table-name "$DYNAMODB_TABLE_NAME" \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region "$AWS_REGION"

  echo "⏳ Waiting for DynamoDB table to be ACTIVE..."
  aws dynamodb wait table-exists \
    --table-name "$DYNAMODB_TABLE_NAME" \
    --region "$AWS_REGION"

  echo "✅ DynamoDB table created"
fi

# ==============================
# TERRAFORM EXECUTION
# ==============================
cd "environments/$ENVIRONMENT"

terraform init -reconfigure
terraform validate

case "$ACTION" in
  plan)
    echo "📄 Terraform plan..."
    terraform plan -out="$PLAN_FILE"
    terraform show -json "$PLAN_FILE" > "$PLAN_FILE.json"
    ;;
  apply)
    echo "🚀 Terraform apply..."
    terraform plan -out="$PLAN_FILE"
    terraform apply "$PLAN_FILE"
    ;;
  destroy)
    echo "🧨 Terraform destroy..."
    terraform plan -destroy -out=destroy.tfplan
    terraform apply destroy.tfplan
    ;;
  *)
    echo "❌ Invalid action: $ACTION"
    echo "Usage: ./terraform_automation.sh [plan|apply|destroy]"
    exit 1
    ;;
esac

echo "🎉 Terraform $ACTION complete for environment: $ENVIRONMENT"


# # Plan only
# ./terraform_automation.sh plan

# # Apply infrastructure
# ./terraform_automation.sh apply

# # Destroy infrastructure
# ./terraform_automation.sh destroy