locals {
  default_app_settings = {
    APPINSIGHTS_SAMPLING_PERCENTAGE     = "5"
    WEBSITE_DNS_SERVER                  = "168.63.129.16" # use Azure-provided DNS
    WEBSITES_ENABLE_APP_SERVICE_STORAGE = "false"
  }

  # each slot needs its own Durable Functions task hub on the shared storage
  app_settings         = merge(local.default_app_settings, var.custom_app_settings, { TaskHubName = "TaskHub" })
  staging_app_settings = merge(local.default_app_settings, var.custom_app_settings, { TaskHubName = "TaskHubStaging" })

  sticky_app_setting_names = concat(["TaskHubName"], var.sticky_app_setting_names)
  cors_allowed_origins     = concat(["https://portal.azure.com"], var.cors_allowed_origins)

  storage_roles = {
    blob  = "Storage Blob Data Contributor"
    queue = "Storage Queue Data Contributor"
    table = "Storage Table Data Contributor"
  }
}

# durable functions storage
module "storage" {
  source = "git::https://github.com/pagopa/terraform-azurerm-v4.git//storage_account?ref=949903493f57a45ca83eeac21da9e18c61624087"

  name                                 = "${replace(var.name, "-", "")}sa"
  resource_group_name                  = var.storage.resource_group_name
  location                             = var.storage.location
  account_kind                         = "StorageV2"
  account_tier                         = "Standard"
  access_tier                          = "Hot"
  account_replication_type             = "ZRS"
  is_hns_enabled                       = true
  blob_versioning_enabled              = false
  blob_delete_retention_days           = var.storage.delete_retention_days
  blob_container_delete_retention_days = var.storage.delete_retention_days
  allow_nested_items_to_be_public      = false
  public_network_access_enabled        = false
  tags                                 = var.tags
}

# durable functions storage private endpoints
resource "azurerm_private_endpoint" "storage" {
  for_each = var.storage.private_dns_zone_ids

  name                = "${module.storage.name}-${each.key}-endpoint"
  location            = var.storage.location
  resource_group_name = var.storage.resource_group_name
  subnet_id           = var.storage.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${module.storage.name}-${each.key}-endpoint"
    private_connection_resource_id = module.storage.id
    is_manual_connection           = false
    subresource_names              = [each.key]
  }

  private_dns_zone_group {
    name                 = "private-dns-zone-group"
    private_dns_zone_ids = [each.value]
  }

  tags = var.tags
}

# main function app
resource "azurerm_linux_function_app" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name

  storage_account_name          = module.storage.name
  storage_uses_managed_identity = true
  service_plan_id               = var.service_plan_id
  client_certificate_enabled    = false
  https_only                    = true
  functions_extension_version   = "~4"
  public_network_access_enabled = false

  ftp_publish_basic_authentication_enabled       = false
  webdeploy_publish_basic_authentication_enabled = false

  site_config {
    always_on                = true
    use_32_bit_worker        = false
    ftps_state               = "Disabled"
    http2_enabled            = true
    minimum_tls_version      = "1.2"
    scm_minimum_tls_version  = "1.2"
    vnet_route_all_enabled   = true
    application_insights_key = var.appinsights_instrumentation_key

    cors {
      allowed_origins     = local.cors_allowed_origins
      support_credentials = true
    }
  }

  app_settings = local.app_settings

  sticky_settings {
    app_setting_names = local.sticky_app_setting_names
  }

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags

  lifecycle {
    ignore_changes = [
      virtual_network_subnet_id,
      site_config[0].application_stack, # managed by CI/CD
      tags["hidden-link: /app-insights-conn-string"],
      tags["hidden-link: /app-insights-instrumentation-key"],
      tags["hidden-link: /app-insights-resource-id"],
      app_settings, # managed directly by devs
    ]
  }
}

# function app storage access
resource "azurerm_role_assignment" "app_storage" {
  for_each = local.storage_roles

  scope                = module.storage.id
  role_definition_name = each.value
  principal_id         = azurerm_linux_function_app.this.identity[0].principal_id
}

# vnet integration
resource "azurerm_app_service_virtual_network_swift_connection" "app" {
  count = var.subnet_id != null ? 1 : 0

  app_service_id = azurerm_linux_function_app.this.id
  subnet_id      = var.subnet_id
}

# private endpoint
resource "azurerm_private_endpoint" "app" {
  count = var.private_endpoint_subnet_id != null ? 1 : 0

  name                = "${azurerm_linux_function_app.this.name}-endpoint"
  location            = azurerm_linux_function_app.this.location
  resource_group_name = azurerm_linux_function_app.this.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${azurerm_linux_function_app.this.name}-endpoint"
    private_connection_resource_id = azurerm_linux_function_app.this.id
    is_manual_connection           = false
    subresource_names              = ["sites"]
  }

  dynamic "private_dns_zone_group" {
    for_each = length(var.private_link_dns_zone_ids) > 0 ? [1] : []
    content {
      name                 = "private-dns-zone-group"
      private_dns_zone_ids = var.private_link_dns_zone_ids
    }
  }

  tags = var.tags
}

# optional staging slot for the function app
resource "azurerm_linux_function_app_slot" "staging" {
  count = var.app_staging_slot_enabled ? 1 : 0

  name            = "staging"
  function_app_id = azurerm_linux_function_app.this.id

  storage_account_name          = module.storage.name
  storage_uses_managed_identity = true
  client_certificate_enabled    = false
  https_only                    = true
  public_network_access_enabled = false

  ftp_publish_basic_authentication_enabled       = false
  webdeploy_publish_basic_authentication_enabled = false

  site_config {
    always_on                = true
    use_32_bit_worker        = false
    ftps_state               = "Disabled"
    http2_enabled            = true
    minimum_tls_version      = "1.2"
    scm_minimum_tls_version  = "1.2"
    vnet_route_all_enabled   = true
    application_insights_key = var.appinsights_instrumentation_key

    cors {
      allowed_origins     = local.cors_allowed_origins
      support_credentials = true
    }
  }

  app_settings = local.staging_app_settings

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags

  lifecycle {
    ignore_changes = [
      virtual_network_subnet_id,
      site_config[0].application_stack, # managed by CI/CD
      tags["hidden-link: /app-insights-conn-string"],
      tags["hidden-link: /app-insights-instrumentation-key"],
      tags["hidden-link: /app-insights-resource-id"],
      app_settings, # managed directly by devs
    ]
  }
}

# staging slot storage access
resource "azurerm_role_assignment" "staging_storage" {
  for_each = var.app_staging_slot_enabled ? local.storage_roles : {}

  scope                = module.storage.id
  role_definition_name = each.value
  principal_id         = azurerm_linux_function_app_slot.staging[0].identity[0].principal_id
}

# staging slot vnet integration
resource "azurerm_app_service_slot_virtual_network_swift_connection" "staging" {
  count = var.app_staging_slot_enabled && var.subnet_id != null ? 1 : 0

  slot_name      = azurerm_linux_function_app_slot.staging[0].name
  app_service_id = azurerm_linux_function_app.this.id
  subnet_id      = var.subnet_id
}

# staging slot private endpoint
resource "azurerm_private_endpoint" "staging" {
  count = var.app_staging_slot_enabled && var.private_endpoint_subnet_id != null ? 1 : 0

  name                = "${azurerm_linux_function_app.this.name}-${azurerm_linux_function_app_slot.staging[0].name}-endpoint"
  location            = azurerm_linux_function_app.this.location
  resource_group_name = azurerm_linux_function_app.this.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${azurerm_linux_function_app.this.name}-${azurerm_linux_function_app_slot.staging[0].name}-endpoint"
    private_connection_resource_id = azurerm_linux_function_app.this.id
    is_manual_connection           = false
    subresource_names              = ["sites-${azurerm_linux_function_app_slot.staging[0].name}"]
  }

  dynamic "private_dns_zone_group" {
    for_each = length(var.private_link_dns_zone_ids) > 0 ? [1] : []
    content {
      name                 = "private-dns-zone-group"
      private_dns_zone_ids = var.private_link_dns_zone_ids
    }
  }

  tags = var.tags
}
