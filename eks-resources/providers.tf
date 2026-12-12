terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = " >=5.0, < 7.0 "
    }
  }
}

provider "aws" {
    region = "ap-south-1"
}

terraform {
    backend "s3" {
        bucket = "eks-resourse-testing"
        key = "eks-resources/terraform.tfstate"
        region = "ap-south-1"
        use_lockfile = true
    }
}