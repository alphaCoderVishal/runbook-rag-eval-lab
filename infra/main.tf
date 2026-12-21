terraform {
  required_version = ">= 1.6"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

variable "name" {
  type        = string
  description = "Lowercase deployment name, up to 24 characters."
  default     = "runbook-rag-lab"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}[a-z0-9]$", var.name)) && !strcontains(var.name, "--")
    error_message = "Use 3 to 24 lowercase letters, digits or single hyphens. Start with a letter and end with a letter or digit."
  }
}

variable "location" {
  type    = string
  default = "centralindia"
}

variable "image" {
  type        = string
  description = "Public container image reference, pinned by digest."

  validation {
    condition     = can(regex("@sha256:[0-9a-f]{64}$", var.image))
    error_message = "Supply a public image reference with a sha256 digest."
  }
}

resource "azurerm_resource_group" "demo" {
  name     = "${var.name}-rg"
  location = var.location
}

resource "azurerm_container_app_environment" "demo" {
  name                = "${var.name}-env"
  location            = azurerm_resource_group.demo.location
  resource_group_name = azurerm_resource_group.demo.name
}

resource "azurerm_container_app" "demo" {
  name                         = var.name
  resource_group_name          = azurerm_resource_group.demo.name
  container_app_environment_id = azurerm_container_app_environment.demo.id
  revision_mode                = "Single"

  template {
    min_replicas = 0
    max_replicas = 1

    container {
      name   = "api"
      image  = var.image
      cpu    = 0.25
      memory = "0.5Gi"

      readiness_probe {
        transport = "HTTP"
        port      = 8000
        path      = "/healthz"
      }
    }
  }

  ingress {
    external_enabled           = true
    allow_insecure_connections = false
    target_port                = 8000

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }
}

output "demo_url" {
  value = "https://${azurerm_container_app.demo.ingress[0].fqdn}/docs"
}
