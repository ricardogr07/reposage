locals {
  # Non-empty only for secrets actually supplied, so no empty env var is set.
  secrets = {
    for k, v in {
      github-token      = var.github_token
      anthropic-api-key = var.anthropic_api_key
      openai-api-key    = var.openai_api_key
    } : k => v if v != ""
  }

  env_names = {
    "github-token"      = "GITHUB_TOKEN"
    "anthropic-api-key" = "ANTHROPIC_API_KEY"
    "openai-api-key"    = "OPENAI_API_KEY"
  }

  container_app_name = "reposage-server"
  # The environment's default_domain is known before the Container App itself,
  # so this avoids a circular reference while matching the app's real public FQDN.
  allowed_host = "${local.container_app_name}.${azurerm_container_app_environment.this.default_domain}"
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = "reposage-law"
  resource_group_name = data.azurerm_resource_group.main.name
  location            = var.location
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "azurerm_container_app_environment" "this" {
  name                       = "reposage-cae"
  resource_group_name        = data.azurerm_resource_group.main.name
  location                   = var.location
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id
}

resource "azurerm_container_app" "server" {
  name                         = local.container_app_name
  container_app_environment_id = azurerm_container_app_environment.this.id
  resource_group_name          = data.azurerm_resource_group.main.name
  revision_mode                = "Single"

  dynamic "secret" {
    for_each = local.secrets
    content {
      name  = secret.key
      value = secret.value
    }
  }

  ingress {
    external_enabled = true
    target_port      = 8000
    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }

  template {
    min_replicas = 0
    max_replicas = 1

    container {
      name   = "reposage-server"
      image  = "ghcr.io/ricardogr07/reposage-server:${var.image_tag}"
      cpu    = 0.25
      memory = "0.5Gi"

      env {
        name  = "REPOSAGE_ALLOWED_HOST"
        value = local.allowed_host
      }

      dynamic "env" {
        for_each = local.secrets
        content {
          name        = local.env_names[env.key]
          secret_name = env.key
        }
      }

      liveness_probe {
        transport = "HTTP"
        port      = 8000
        path      = "/health"
      }

      readiness_probe {
        transport = "HTTP"
        port      = 8000
        path      = "/health"
      }
    }
  }
}
