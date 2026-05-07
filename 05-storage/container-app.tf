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
    target_port      = 8080
    transport        = "auto"
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  template {
    container {
      name   = "azure-aca-storage"
      image  = "docker.io/lethinhlk/aca-storagemgmt:1.0"
      cpu    = 0.25
      memory = "0.5Gi"
      env {
        name  = "STORAGE_ACCOUNT_URL"
        value = azurerm_storage_account.storage.primary_blob_endpoint
      }
    }
  }
}

resource "azurerm_role_assignment" "blob_contributor" {
  scope                = azurerm_storage_account.storage.id
  role_definition_name = "Storage Blob Data Contributor"

  # Principal ID of the System-Assigned identity created with the Container App.
  principal_id = azurerm_container_app.hello-world-aca.identity[0].principal_id
  depends_on   = [azurerm_container_app.hello-world-aca, azurerm_storage_account.storage]
}