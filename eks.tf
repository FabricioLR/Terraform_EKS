terraform {
    required_version = ">= 1.3.0"

    required_providers {
        aws = {
            source  = "hashicorp/aws"
            version = ">= 6.0.0"
        }
        helm = {
            source  = "hashicorp/helm"
            version = ">= 3.0.0"
        }
        cloudflare = {
            source  = "cloudflare/cloudflare"
            version = "~> 5"
        }
        kubernetes = {
            source  = "hashicorp/kubernetes"
        }
    }
}

provider "aws" {
    region = "sa-east-1"
}

provider "kubernetes" {
    config_path = "~/.kube/config"
}

provider "helm" {
    kubernetes = {
        config_path = "~/.kube/config"
    }
}

variable "cloudflare_api_token" {
  type        = string
  description = "The API Token for authenticating with Cloudflare"
  sensitive   = true
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

data "aws_availability_zones" "available" {
    filter {
        name   = "opt-in-status"
        values = ["opt-in-not-required"]
    }
}

module "vpc" {
    source  = "terraform-aws-modules/vpc/aws"
    version = "6.6.1"

    name = "eks-cluster-vpc"
    cidr = "10.0.0.0/16"

    azs  = slice(data.aws_availability_zones.available.names, 0, 3)
    private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
    public_subnets  = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]

    enable_nat_gateway   = true
    single_nat_gateway   = true
    enable_dns_hostnames = true

    public_subnet_tags = {
            "kubernetes.io/cluster/eks-cluster" = "shared"
            "kubernetes.io/role/elb" = 1
    }

    private_subnet_tags = {
            "kubernetes.io/cluster/eks-cluster" = "shared"
            "kubernetes.io/role/internal-elb" = 1
    }
}

module "eks" {
    source  = "terraform-aws-modules/eks/aws"
    version = "~> 21.0"

    name               = "eks-cluster"
    kubernetes_version = "1.33"

    vpc_id = module.vpc.vpc_id
    subnet_ids = module.vpc.private_subnets
    
    endpoint_public_access = true
    endpoint_private_access = true
    enable_cluster_creator_admin_permissions = true

    addons = {
        coredns = {}
        eks-pod-identity-agent = {
            before_compute = true
        }
        kube-proxy = {}
        vpc-cni = {
            before_compute = true
        }
    }


    eks_managed_node_groups = {
        one = {
            name = "node-group-1"

            ami_type = "AL2023_x86_64_STANDARD"
            instance_types = ["t3.small"]

            min_size     = 1
            max_size     = 1
            desired_size = 1
        }

        two = {
            name = "node-group-2"

            ami_type = "AL2023_x86_64_STANDARD"
            instance_types = ["t3.small"]

            min_size     = 1
            max_size     = 1
            desired_size = 1
        }
    }
}

