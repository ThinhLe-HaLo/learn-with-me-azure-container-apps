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
  secret {
    name = "mysql-db-password"
    # Sourced from Key Vault via the System-Assigned identity. Direct reference left as a comment
    # for readers comparing the two approaches.
    //value = azurerm_mysql_flexible_server.mysql.administrator_password
    key_vault_secret_id = azurerm_key_vault_secret.mysql_password_secret.versionless_id
    identity            = "System"
  }

  ingress {
    external_enabled = true
    target_port      = 8082
    transport        = "auto"
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  template {
    container {
      name   = "hello-world-container"
      image  = "docker.io/lethinhlk/loginsinhvien_mgmt:1.0"
      cpu    = 0.25
      memory = "0.5Gi"
      env {
        name = "DB_HOST"
        # FQDN of the MySQL Flexible Server, populated after creation.
        value = azurerm_mysql_flexible_server.mysql.fqdn
      }

      env {
        name = "DB_USER"
        # Administrator login configured on the MySQL server.
        value = azurerm_mysql_flexible_server.mysql.administrator_login
      }

      env {
        name = "DB_NAME"
        # Logical database name (could also be a literal string).
        value = azurerm_mysql_flexible_database.mysql_db.name
      }
      env {
        name        = "DB_PASS"
        secret_name = "mysql-db-password" # References the secret block defined above.
      }
    }
    /*
    # KEDA scale rule using Managed Identity (instead of a connection string).
    # Enable when you want event-driven autoscaling against a Storage Queue.
    custom_scale_rule {
      name             = "storage-queue-autoscaling"
      custom_rule_type = "azure-queue"
      metadata = {
        queueName     = azurerm_storage_queue.queue.name
        queueLength   = "3"
        accountName   = "acakedastorage"
      }
  }
 }
  lifecycle {
    ignore_changes = [
      template[0].custom_scale_rule,
      template[0].azure_queue_scale_rule
    ]
  }
  */
  }
  /*
# Workaround that flips the scale rule's identity to System after creation.
# Required because the AzureRM provider didn't yet expose the field at the time of writing.
resource "null_resource" "enable_mi_for_scale_rule" {
  depends_on = [azurerm_container_app.hello-world-aca]

  triggers = {
    aca_id = azurerm_container_app.hello-world-aca.id
  }

  provisioner "local-exec" {
    # Use 'azureQueue' (uppercase Q) per Azure's error message.
    command = "az resource update --ids ${azurerm_container_app.hello-world-aca.id} --set properties.template.scale.rules[0].azureQueue.identity=System"
  }
*/
}