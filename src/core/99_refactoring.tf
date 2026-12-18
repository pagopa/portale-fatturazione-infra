moved {
  from = azurerm_log_analytics_workspace.log_analytics_workspace
  to   = azurerm_log_analytics_workspace.law
}


moved {
  from = module.vnet.azurerm_virtual_network.this
  to   = azurerm_virtual_network.primary
}

moved {
  from = module.secondary_vnet.azurerm_virtual_network.this
  to   = azurerm_virtual_network.secondary
}

moved {
  from = module.private_endpoint_snet.azurerm_subnet.this
  to   = azurerm_subnet.private_endpoint
}
moved {
  from = module.private_endpoint_secondary_snet.azurerm_subnet.this
  to   = azurerm_subnet.private_endpoint_secondary
}
moved {
  from = module.vpn_snet.azurerm_subnet.this
  to   = azurerm_subnet.vpn
}
moved {
  from = module.dns_fwd_snet.azurerm_subnet.this
  to   = azurerm_subnet.dns_fwd
}
moved {
  from = module.agw_snet.azurerm_subnet.this
  to   = azurerm_subnet.agw
}

moved {
  from = azurerm_resource_group.grafana_dashboard_rg
  to   = azurerm_resource_group.grafana_dashboard
}

moved {
  from = azurerm_monitor_scheduled_query_rules_alert.detect_sdi_code_modification
  to   = azurerm_monitor_scheduled_query_rules_alert.detect_sdi_code_modification[0]
}
moved {
  from = azurerm_monitor_action_group.notify_sdi_code_modification
  to   = azurerm_monitor_action_group.notify_sdi_code_modification[0]
}

moved {
  from = azurerm_resource_group.grafana_dashboard
  to   = azurerm_resource_group.grafana_dashboard[0]
}
moved {
  from = azurerm_dashboard_grafana.grafana_dashboard
  to   = azurerm_dashboard_grafana.grafana_dashboard[0]
}

# app_api hand-written resources moved into module.app_api.
# Migrates existing state to the new module addresses, avoiding destroy/recreate.
# Safe to remove once applied across all envs.
moved {
  from = azurerm_linux_web_app.app_api
  to   = module.app_api.azurerm_linux_web_app.this
}

moved {
  from = azurerm_app_service_virtual_network_swift_connection.app_api
  to   = module.app_api.azurerm_app_service_virtual_network_swift_connection.app[0]
}

moved {
  from = azurerm_private_endpoint.app_api
  to   = module.app_api.azurerm_private_endpoint.app[0]
}

moved {
  from = azurerm_linux_web_app_slot.app_api_staging[0]
  to   = module.app_api.azurerm_linux_web_app_slot.staging[0]
}

moved {
  from = azurerm_app_service_slot_virtual_network_swift_connection.app_api_staging[0]
  to   = module.app_api.azurerm_app_service_slot_virtual_network_swift_connection.staging[0]
}

moved {
  from = azurerm_private_endpoint.app_api_staging[0]
  to   = module.app_api.azurerm_private_endpoint.staging[0]
}

# Durable Function Apps and their supporting resources moved into the shared module.
moved {
  from = module.api_func_storage
  to   = module.api_func.module.storage
}

moved {
  from = azurerm_private_endpoint.api_func_storage_blob
  to   = module.api_func.azurerm_private_endpoint.storage["blob"]
}

moved {
  from = azurerm_private_endpoint.api_func_storage_queue
  to   = module.api_func.azurerm_private_endpoint.storage["queue"]
}

moved {
  from = azurerm_private_endpoint.api_func_storage_table
  to   = module.api_func.azurerm_private_endpoint.storage["table"]
}

moved {
  from = azurerm_linux_function_app.api
  to   = module.api_func.azurerm_linux_function_app.this
}

moved {
  from = azurerm_role_assignment.api_func_storage_blob_contributor
  to   = module.api_func.azurerm_role_assignment.app_storage["blob"]
}

moved {
  from = azurerm_role_assignment.api_func_storage_queue_contributor
  to   = module.api_func.azurerm_role_assignment.app_storage["queue"]
}

moved {
  from = azurerm_role_assignment.api_func_storage_table_contributor
  to   = module.api_func.azurerm_role_assignment.app_storage["table"]
}

moved {
  from = azurerm_app_service_virtual_network_swift_connection.api_func
  to   = module.api_func.azurerm_app_service_virtual_network_swift_connection.app[0]
}

moved {
  from = azurerm_private_endpoint.api_func
  to   = module.api_func.azurerm_private_endpoint.app[0]
}

moved {
  from = module.integration_func_storage
  to   = module.integration_func.module.storage
}

moved {
  from = azurerm_private_endpoint.integration_func_storage_blob
  to   = module.integration_func.azurerm_private_endpoint.storage["blob"]
}

moved {
  from = azurerm_private_endpoint.integration_func_storage_queue
  to   = module.integration_func.azurerm_private_endpoint.storage["queue"]
}

moved {
  from = azurerm_private_endpoint.integration_func_storage_table
  to   = module.integration_func.azurerm_private_endpoint.storage["table"]
}

moved {
  from = azurerm_linux_function_app.integration
  to   = module.integration_func.azurerm_linux_function_app.this
}

moved {
  from = azurerm_role_assignment.integration_func_storage_blob_contributor
  to   = module.integration_func.azurerm_role_assignment.app_storage["blob"]
}

moved {
  from = azurerm_role_assignment.integration_func_storage_queue_contributor
  to   = module.integration_func.azurerm_role_assignment.app_storage["queue"]
}

moved {
  from = azurerm_role_assignment.integration_func_storage_table_contributor
  to   = module.integration_func.azurerm_role_assignment.app_storage["table"]
}

moved {
  from = azurerm_app_service_virtual_network_swift_connection.integration_func
  to   = module.integration_func.azurerm_app_service_virtual_network_swift_connection.app[0]
}

moved {
  from = azurerm_private_endpoint.integration_func
  to   = module.integration_func.azurerm_private_endpoint.app[0]
}

moved {
  from = azurerm_linux_function_app_slot.integration_staging[0]
  to   = module.integration_func.azurerm_linux_function_app_slot.staging[0]
}

moved {
  from = azurerm_role_assignment.integration_staging_func_storage_blob_contributor[0]
  to   = module.integration_func.azurerm_role_assignment.staging_storage["blob"]
}

moved {
  from = azurerm_role_assignment.integration_staging_func_storage_queue_contributor[0]
  to   = module.integration_func.azurerm_role_assignment.staging_storage["queue"]
}

moved {
  from = azurerm_role_assignment.integration_staging_func_storage_table_contributor[0]
  to   = module.integration_func.azurerm_role_assignment.staging_storage["table"]
}

moved {
  from = azurerm_app_service_slot_virtual_network_swift_connection.integration_func_staging[0]
  to   = module.integration_func.azurerm_app_service_slot_virtual_network_swift_connection.staging[0]
}

moved {
  from = azurerm_private_endpoint.integration_staging_func[0]
  to   = module.integration_func.azurerm_private_endpoint.staging[0]
}

