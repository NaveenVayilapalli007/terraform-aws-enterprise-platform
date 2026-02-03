module "vpc" {
  source      = "../modules/vpc"
  cidr_block  = "10.0.0.0/16"
  environment = var.environment
  tags        = local.tags
}

module "security" {
  source      = "../modules/security"
  vpc_id      = module.vpc.vpc_id
  tags        = local.tags
}

module "iam" {
  source = "../modules/iam"
}

module "alb" {
  source         = "../modules/alb"
  vpc_id         = module.vpc.vpc_id
  subnets        = module.vpc.public_subnets
  security_group = module.security.alb_sg
  tags           = local.tags
}

module "asg" {
  source             = "../modules/asg"
  subnets            = module.vpc.private_subnets
  alb_target_group   = module.alb.target_group_arn
  instance_sg        = module.security.ec2_sg
  iam_instance_role  = module.iam.ec2_role
  tags               = local.tags
}

module "rds" {
  source         = "../modules/rds"
  subnets        = module.vpc.private_subnets
  security_group = module.security.rds_sg
  tags           = local.tags
}
