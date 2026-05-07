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
  /*
  # Multi-revision traffic split: send 50% to a previous revision, 50% to the latest.
  # Requires revision_mode = "Multiple" above. Try this once you've deployed a second revision.
  traffic_weight {
    revision_suffix = "rev1"
    percentage      = 50
  }

  traffic_weight {
    latest_revision = true
    percentage      = 50
  }
  */
  template {
    revision_suffix = "rev1" # second revision
    volume {
      name         = "shared-logs-volume"
      storage_type = "EmptyDir"
    }
    container {
      name    = "hello-world-container-02"
      image   = "docker.io/lethinhlk/helloweb02:1.0"
      cpu     = 0.25
      memory  = "0.5Gi"
      command = ["/bin/sh", "-c", "while true; do echo \"[Main App] Transaction succeeded at $(date)\" >> /app-logs/access.log; sleep 5; done"]

      # Mount the shared volume into this container under /app-logs.
      volume_mounts {
        name = "shared-logs-volume"
        path = "/app-logs"
      }
    }
    container {
      name   = "sidecar-log-forwarder"
      image  = "alpine:latest"
      cpu    = 0.25
      memory = "0.5Gi"

      # Log-forwarder sidecar: streams the file the main container writes.
      command = ["/bin/sh", "-c", "tail -f /app-logs/access.log"]

      # Mount the same shared volume here so this container can see the file.
      volume_mounts {
        name = "shared-logs-volume"
        path = "/app-logs"
      }
    }
  }
}