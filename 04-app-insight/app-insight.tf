resource "azurerm_application_insights" "aca_app_insights" {
  name                = "app-insights-hello-world"
  location            = var.location
  resource_group_name = azurerm_resource_group.aca-resource-group.name

  # Workspace-based Application Insights, sharing the Log Analytics workspace as the ACA env.
  workspace_id     = azurerm_log_analytics_workspace.aca-log-analytics-workspace.id
  application_type = "web" # Suitable for Python/Flask, Node.js, etc.
}