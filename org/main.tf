terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = { source = "hashicorp/aws", version =  "~> 6.0"} # Settings for terraform itself.
  }
  
}

provider "aws" { 
    region = "eu-west-1" # configure the provider.
}

resource "aws_organizations_organization" "org" { # Declaring AWS org mngt setup
    feature_set = "ALL" # enabling full AWS org capab including SCPs and OUs not restricted to billing alone

    aws_service_access_principals = [  # Authority for specific aws service accross member acct
        "sso.amazonaws.com",  #IAM Identity provider
        "cloudtrail.amazonaws.com", #org-wide audit trail
        "account.amazonaws.com", # manage memeber account accross settings centrally.
    ]
    enabled_policy_types = ["SERVICE_CONTROL_POLICY"]
}

locals {
  root_id = aws_organizations_organization.org.roots[0].id 
}

resource "aws_organizations_organizational_unit" "workloads" {
    name = "workloads"
    parent_id = local.root_id
}

output "org_id"{ value = aws_organizations_organization.org.id}
output "workloads_ou"{ value = aws_organizations_organizational_unit.workloads.id}
