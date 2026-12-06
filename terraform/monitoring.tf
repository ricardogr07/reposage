# Corresponds to the ARM resource type Microsoft.Insights/metricAlerts.
# Complements the app-level reposage_requests_total / reposage_request_latency_ms
# metrics observability.py emits (visible via REPOSAGE_OTEL_CONSOLE or an OTLP
# collector) with a platform-level signal Azure Monitor can act on without one:
# repeated container restarts mean crash loops or failing health probes.
resource "azurerm_monitor_action_group" "alerts" {
  count               = var.alert_email_address != "" ? 1 : 0
  name                = "reposage-alerts"
  resource_group_name = data.azurerm_resource_group.main.name
  short_name          = "reposage"

  email_receiver {
    name                    = "oncall"
    email_address           = var.alert_email_address
    use_common_alert_schema = true
  }
}

resource "azurerm_monitor_metric_alert" "server_restarts" {
  count               = var.alert_email_address != "" ? 1 : 0
  name                = "reposage-server-restarts"
  resource_group_name = data.azurerm_resource_group.main.name
  scopes              = [azurerm_container_app.server.id]
  description         = "reposage-server restarted more than twice in 15 minutes. Check revision health and probe failures."
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.App/containerApps"
    metric_name      = "RestartCount"
    aggregation      = "Maximum"
    operator         = "GreaterThan"
    threshold        = 2
  }

  action {
    action_group_id = azurerm_monitor_action_group.alerts[0].id
  }
}
