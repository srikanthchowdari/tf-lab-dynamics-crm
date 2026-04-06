terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "crm-lab-terraform-state-358311272498"
    key            = "dynamics-crm/terraform.tfstate"
    region         = "ap-southeast-2"
    dynamodb_table = "crm-lab-tf-locks"
    encrypt        = true
  }
}

provider "aws" {
  region = "ap-southeast-2"
}
