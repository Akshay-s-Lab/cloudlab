locals {
  repositories = {
    cloudlab     = "repo:Akshay-s-Lab@353726497/cloudlab@1449321226"
    cloudlab-pvt = "repo:Akshay-s-Lab@353726497/cloudlab-pvt@1473443675"
    homelab      = "repo:Akshay-s-Lab@353726497/homelab@1449321072"
  }

  main_branch  = "ref:refs/heads/main"
  pull_request = "pull_request"

  cloudlab_state_keys = ["cloudlab/terraform.tfstate", "cloudlab/cluster.tfstate"]
}

module "tenancy_1" {
  source = "./modules/github-trust"

  tenancy_id   = var.tenancy_1_ocid
  state_bucket = var.state_bucket

  identities = {
    ci-cloudlab-apply = {
      subject       = "${local.repositories.cloudlab}:${local.main_branch}"
      administrator = true
    }
    ci-cloudlab-plan = {
      subject           = "${local.repositories.cloudlab}:${local.pull_request}"
      read_all          = true
      locked_state_keys = local.cloudlab_state_keys
    }
    ci-cloudlab-pvt-apply = {
      subject            = "${local.repositories.cloudlab-pvt}:${local.main_branch}"
      written_state_keys = ["cloudlab-pvt/terraform.tfstate"]
    }
    ci-cloudlab-pvt-plan = {
      subject           = "${local.repositories.cloudlab-pvt}:${local.pull_request}"
      locked_state_keys = ["cloudlab-pvt/terraform.tfstate"]
    }
    ci-homelab-apply = {
      subject            = "${local.repositories.homelab}:${local.main_branch}"
      written_state_keys = ["cloudlab/proxmox.tfstate"]
    }
    ci-homelab-plan = {
      subject           = "${local.repositories.homelab}:${local.pull_request}"
      locked_state_keys = ["cloudlab/proxmox.tfstate"]
    }
  }

  providers = {
    oci = oci.tenancy_1
  }
}

module "tenancy_2" {
  source = "./modules/github-trust"

  tenancy_id = var.tenancy_2_ocid

  identities = {
    ci-cloudlab-apply = {
      subject       = "${local.repositories.cloudlab}:${local.main_branch}"
      administrator = true
    }
    ci-cloudlab-plan = {
      subject  = "${local.repositories.cloudlab}:${local.pull_request}"
      read_all = true
    }
  }

  providers = {
    oci = oci.tenancy_2
  }
}
