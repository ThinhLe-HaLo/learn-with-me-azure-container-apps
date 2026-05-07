resource "azurerm_container_app_environment" "aca-keda-environment" {
  name                       = var.aca_env_name
  location                   = var.location
  resource_group_name        = azurerm_resource_group.aca-resource-group.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.aca-log-analytics-workspace.id
  workload_profile {
    name                  = "prod_profile"
    workload_profile_type = "D4"
    minimum_count         = 0
    maximum_count         = 10
  }
}

resource "azurerm_container_app" "default-aca" {
  name                         = "default-app"
  container_app_environment_id = azurerm_container_app_environment.aca-keda-environment.id
  resource_group_name          = azurerm_resource_group.aca-resource-group.name
  revision_mode                = "Single"
  identity {
    type = "SystemAssigned"
  }
  workload_profile_name = "prod_profile"

  ingress {
    external_enabled = true
    target_port      = 8081
    transport        = "auto"
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  template {
    container {
      name   = "default-container"
      image  = "docker.io/lethinhlk/helloweb02:2.0"
      cpu    = 0.25
      memory = "0.5Gi"
    }
  }
}

resource "azapi_resource_action" "aca-disable-public" {
  type        = "Microsoft.App/managedEnvironments@2024-10-02-preview"
  resource_id = azurerm_container_app_environment.aca-keda-environment.id
  method      = "PATCH"
  body = {
    properties = {
      publicNetworkAccess = "Disabled"
    }
  }
}
