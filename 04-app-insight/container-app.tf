resource "azurerm_container_app_environment" "aca-keda-environment" {
  name                       = var.aca_env_name
  location                   = var.location
  resource_group_name        = azurerm_resource_group.aca-resource-group.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.aca-log-analytics-workspace.id
}

resource "azurerm_container_app" "hello-world-aca" {
  name                         = "hello-world-app"
  container_app_environment_id = azurerm_container_app_environment.aca-keda-environment.id
  resource_group_name          = azurerm_resource_group.aca-resource-group.name
  revision_mode                = "Single"
  identity {
    type = "SystemAssigned"
  }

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
      name   = "hello-world-container"
      image  = "docker.io/lethinhlk/helloweb02:7.0"
      cpu    = 0.25
      memory = "0.5Gi"
      env {
        name  = "APPLICATIONINSIGHTS_CONNECTION_STRING"
        value = azurerm_application_insights.aca_app_insights.connection_string
      }
      # Wait for Flask + OpenTelemetry to finish initializing before serving traffic.
      startup_probe {
        transport               = "TCP"
        port                    = 8081
        initial_delay           = 5  # Wait 5 s before the first probe.
        interval_seconds        = 3  # Probe every 3 s afterwards.
        failure_count_threshold = 10 # 10 consecutive failures = container marked unhealthy.
      }
    }
  }
}