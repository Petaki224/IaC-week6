terraform {
  required_version = ">= 1.6"

  # state staat vast op mini02, want de runner maakt zijn werkmap steeds leeg
  backend "local" {
    path = "/home/evius/terraform-state/iac-week6.tfstate"
  }

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.124"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "proxmox" {
  endpoint  = var.pm_endpoint
  api_token = var.pm_api_token
  insecure  = true # proxmox heeft een eigen certificaat

  # cloud-init bestanden gaan via ssh naar proxmox
  ssh {
    username    = "root"
    private_key = file(pathexpand(var.pm_ssh_private_key_file))
  }
}

# inloggen met service principal, gegevens komen uit github secrets
# die mag alleen in rg-iac, daarom geen provider registratie
# (Had problemen dit rechtstreekts te doen met eigen account dus maar op de nette manier in azure gedaan voor applicaties)
provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
}
