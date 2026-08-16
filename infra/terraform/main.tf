data "aws_availability_zones" "available" { state = "available" }

locals {
  name = "${var.project}-${var.environment}"
  azs  = slice(data.aws_availability_zones.available.names, 0, 3)
  tags = { Project = var.project, Environment = var.environment, ManagedBy = "Terraform" }
}

module "vpc" {
  source               = "terraform-aws-modules/vpc/aws"
  version              = "5.16.0"
  name                 = local.name
  cidr                 = var.vpc_cidr
  azs                  = local.azs
  private_subnets      = [for i, _ in local.azs : cidrsubnet(var.vpc_cidr, 4, i)]
  public_subnets       = [for i, _ in local.azs : cidrsubnet(var.vpc_cidr, 4, i + 8)]
  enable_nat_gateway   = true
  single_nat_gateway   = true # Cost-conscious dev setting. Use one NAT per AZ in production.
  enable_dns_hostnames = true
  public_subnet_tags   = { "kubernetes.io/role/elb" = "1" }
  private_subnet_tags  = { "kubernetes.io/role/internal-elb" = "1" }
  tags                 = local.tags
}

module "eks" {
  source                         = "terraform-aws-modules/eks/aws"
  version                        = "20.31.1"
  cluster_name                   = local.name
  cluster_version                = var.cluster_version
  cluster_endpoint_public_access = true
  enable_irsa                    = true
  vpc_id                         = module.vpc.vpc_id
  subnet_ids                     = module.vpc.private_subnets
  eks_managed_node_groups = {
    default = { instance_types = ["t3.medium"], min_size = 2, max_size = 4, desired_size = 2 }
  }
  tags = local.tags
}

resource "aws_ecr_repository" "app" {
  name                 = "${local.name}/sentinel-api"
  image_tag_mutability = "IMMUTABLE"
  image_scanning_configuration { scan_on_push = true }
  tags = local.tags
}

resource "aws_ecr_lifecycle_policy" "app" {
  repository = aws_ecr_repository.app.name
  policy     = jsonencode({ rules = [{ rulePriority = 1, description = "Keep the last 30 images", selection = { tagStatus = "any", countType = "imageCountMoreThan", countNumber = 30 }, action = { type = "expire" } }] })
}
