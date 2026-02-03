# Terraform Enterprise Platform (AWS)

This repository contains a **production-grade, modular Terraform setup** for deploying an **enterprise-ready AWS infrastructure platform** with strict environment isolation (`dev` and `prod`).

This project is designed to reflect **real-world Terraform practices** used by professional Platform, DevOps, and Cloud Engineers.

---

## 🏗️ What This Project Builds

The infrastructure created by this project includes:

- Custom VPC with public and private subnets
- Application Load Balancer (ALB)
- Auto Scaling Group (EC2)
- RDS (MySQL) database
- IAM roles and instance profiles
- Security Groups with least-privilege rules
- Remote Terraform state with locking (S3 + DynamoDB)

---

## 📂 Repository Structure

```
terraform-enterprise-platform/
├── environments/
│   ├── dev/
│   │   ├── backend.tf        # Dev remote backend configuration
│   │   ├── main.tf           # Dev environment entry point
│   │   ├── tfplan            # Saved execution plan (DO NOT COMMIT)
│   │   └── tfplan.json       # Plan output (DO NOT COMMIT)
│   └── prod/
│       ├── backend.tf        # Prod remote backend configuration
│       └── main.tf           # Prod environment entry point
│
├── global/
│   ├── versions.tf           # Terraform & provider versions
│   ├── providers.tf          # AWS provider configuration
│   ├── variables.tf          # Global input variables
│   ├── locals.tf             # Common locals and tags
│   └── main.tf               # Root module orchestration
│
├── modules/
│   ├── vpc/                  # VPC and subnet resources
│   ├── security/             # Security groups
│   ├── alb/                  # Application Load Balancer
│   ├── asg/                  # Auto Scaling Group
│   ├── rds/                  # RDS database
│   └── iam/                  # IAM roles and instance profiles
│
└── README.md
```

---

## 🚀 Deployment Workflow

### Run bash script to automate the workflow
- Go to folder where the bootstrap_and_deploy.sh resides
- In terminal, ./bootstrap_and_deploy.sh plan --> Planning the infra
- In terminal, ./bootstrap_and_deploy.sh apply --> Creating the infra
- In terminal, ./bootstrap_and_deploy.sh destroy --> Destroying the infra

### 1️⃣ Prerequisites

- Terraform **>= 1.5**
- AWS CLI installed and configured
- S3 bucket and DynamoDB table already created for Terraform backend

Verify AWS credentials:
```bash
aws sts get-caller-identity
```

---

### 2️⃣ Initialize Terraform

```bash
cd environments/dev
terraform init -reconfigure
```

---

### 3️⃣ Validate Configuration

```bash
terraform validate
```

---

### 4️⃣ Create an Immutable Execution Plan

```bash
terraform plan -out=tfplan
```

Optional (human-readable or CI/CD usage):
```bash
terraform show tfplan
terraform show -json tfplan > tfplan.json
```

---

### 5️⃣ Apply Using the Saved Plan

```bash
terraform apply tfplan
```

This guarantees:
- No configuration drift
- No accidental changes
- Safe production deployments

---

## 🔐 State & Backend Management

- **Remote backend**: Amazon S3
- **State locking**: DynamoDB
- **Environment isolation**: Separate state files per environment

Example backend configuration:
```hcl
bucket         = "terraform-enterprise-state-bucket"
key            = "dev/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "terraform-locks"
```

---

## 🧠 Design Principles

- Modules behave like functions (explicit inputs and outputs)
- No environment-specific logic inside modules
- Centralized tagging strategy
- Auto Scaling Group tags propagate to EC2 instances
- Plan and apply are always separated
- CI/CD-ready structure

---

## ⚠️ Security Notes

- **Never commit AWS credentials**
- Files like `tfplan`, `tfplan.json`, and `*.csv` must never be pushed to GitHub
- RDS password is hardcoded for demo purposes only and should be replaced with AWS Secrets Manager
- Always rotate credentials if exposed

---

## 🚫 Files That Must NOT Be Committed

Add the following to `.gitignore`:

```gitignore
.terraform/
*.tfstate
*.tfstate.*
*.tfvars
*.tfplan
tfplan
tfplan.json
*.csv
*.pem
*.key
.env
.aws/
.vscode/
.idea/
.DS_Store
```

---

## 🔧 Future Enhancements

- NAT Gateway and private route tables
- Secrets Manager integration for database credentials
- `tfvars` per environment
- GitHub Actions CI/CD pipeline
- HTTPS with ACM certificates
- Multi-account AWS architecture
- Terraform Cloud / Enterprise support

---

## 👤 Author

**Naveen Vayilapalli**  
Terraform • AWS • Platform Engineering • Data Engineering

---

## 📜 License

MIT License
