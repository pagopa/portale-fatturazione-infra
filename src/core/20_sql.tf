#tfsec:ignore:azure-database-enable-audit
resource "azurerm_mssql_server" "this" {
  name                = format("%s-%s", local.project, "sqls")
  resource_group_name = data.azurerm_resource_group.analytics.name
  location            = data.azurerm_resource_group.analytics.location
  version             = var.sql_version
  # admin auth
  azuread_administrator {
    # this SHOULD be true, but cannot be done right away.
    # there are some clients that need a brutal SQL Server authentication, like PowerBI.
    azuread_authentication_only = false
    login_username              = data.azuread_group.adgroup_admins.display_name
    object_id                   = data.azuread_group.adgroup_admins.object_id
    tenant_id                   = data.azurerm_client_config.current.tenant_id
  }
  public_network_access_enabled = false
  minimum_tls_version           = "1.2"
  tags                          = var.tags

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_mssql_database" "this" {
  # the weird UAT name is due to historical reasons
  name                 = format("%s-%s%s", local.project, "db", var.env_short == "u" ? "-20240128" : "")
  server_id            = azurerm_mssql_server.this.id
  collation            = "SQL_Latin1_General_CP1_CI_AS"
  max_size_gb          = var.sql_database_max_size_gb
  sku_name             = var.sql_database_sku_name
  read_scale           = var.sql_database_read_scale
  zone_redundant       = false
  storage_account_type = "Zone"

  short_term_retention_policy {
    retention_days = var.sql_database_backup_retention_days
  }

  dynamic "long_term_retention_policy" {
    for_each = var.sql_database_ltr_monthly_retention != null || var.sql_database_ltr_yearly_retention != null ? [1] : []
    content {
      monthly_retention = var.sql_database_ltr_monthly_retention
      yearly_retention  = var.sql_database_ltr_yearly_retention
      week_of_year      = var.sql_database_ltr_yearly_retention != null ? var.sql_database_ltr_week_of_year : null
    }
  }

  tags = var.tags

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_private_endpoint" "sql" {
  name                = format("%s-endpoint", azurerm_mssql_server.this.name)
  location            = data.azurerm_resource_group.analytics.location
  resource_group_name = data.azurerm_resource_group.analytics.name
  subnet_id           = data.azurerm_subnet.private_endpoint.id
  private_service_connection {
    name                           = format("%s-endpoint", azurerm_mssql_server.this.name)
    private_connection_resource_id = azurerm_mssql_server.this.id
    is_manual_connection           = false
    subresource_names              = ["sqlServer"]
  }
  private_dns_zone_group {
    name                 = "private-dns-zone-group"
    private_dns_zone_ids = [local.privatelink_dns_zone_ids.sqldatabase]
  }
  tags = var.tags
}
