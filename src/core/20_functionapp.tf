locals {
  function_storage = {
    resource_group_name        = data.azurerm_resource_group.analytics.name
    location                   = var.secondary_location
    delete_retention_days      = var.storage_delete_retention_days
    private_endpoint_subnet_id = data.azurerm_subnet.private_endpoint_secondary.id
    private_dns_zone_ids = {
      blob  = local.privatelink_dns_zone_ids.storage_blob
      queue = local.privatelink_dns_zone_ids.storage_queue
      table = local.privatelink_dns_zone_ids.storage_table
    }
  }
}

# Internal Durable Function App for long-running tasks. Its name is historical.
module "api_func" {
  source = "./_modules/azure_function_app"

  name                = "${local.project}-api-func"
  resource_group_name = data.azurerm_resource_group.app.name
  location            = data.azurerm_resource_group.app.location
  service_plan_id     = azurerm_service_plan.app.id

  storage                    = local.function_storage
  subnet_id                  = data.azurerm_subnet.app.id
  private_endpoint_subnet_id = data.azurerm_subnet.private_endpoint.id
  private_link_dns_zone_ids  = [local.privatelink_dns_zone_ids.appservice]

  appinsights_instrumentation_key         = azurerm_application_insights.application_insights.instrumentation_key
  publishing_basic_authentication_enabled = false

  custom_app_settings = {
    CONNECTION_STRING = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=ConnectionString)"
    SMTP              = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=Smtp)"
    SMTP_PORT         = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=SmtpPort)"
    SMTP_AUTH         = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=SmtpAuth)"
    SMTP_PASSWORD     = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=SmtpPassword)"
    ACCESSTOKEN       = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=ACCESSTOKEN)"
    CLIENTID          = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=CLIENTID)"
    CLIENTSECRET      = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=CLIENTSECRET)"
    FROM              = "no-reply_fatturazione@pagopa.it"
    FROMNAME          = "pagoPA"
    REFRESHTOKEN      = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=REFRESHTOKEN)"

    StorageRELAccountName       = module.public_storage.name
    StorageRELAccountKey        = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=${azurerm_key_vault_secret.public_storage_key.name})"
    StorageRELBlobContainerName = "relrighe"

    StorageNotificheAccountKey        = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=${azurerm_key_vault_secret.public_storage_key.name})"
    StorageNotificheAccountName       = module.public_storage.name
    StorageNotificheBlobContainerName = "notifiche"

    ModuloCommessaSEND            = "${var.send_api_url}/pn-portfat-in/file-ready-event"
    ModuloCommessaSENDAccountKey  = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=SENDAccountKey)"
    ModuloCommessaSENDFileVersion = "1.0.0"
  }

  tags = var.tags
}

# Durable Function App exposed through the Application Gateway.
module "integration_func" {
  source = "./_modules/azure_function_app"

  name                = "${local.project}-integration-func"
  resource_group_name = data.azurerm_resource_group.app.name
  location            = data.azurerm_resource_group.app.location
  service_plan_id     = azurerm_service_plan.app.id

  storage                    = local.function_storage
  subnet_id                  = data.azurerm_subnet.app.id
  private_endpoint_subnet_id = data.azurerm_subnet.private_endpoint.id
  private_link_dns_zone_ids  = [local.privatelink_dns_zone_ids.appservice]

  appinsights_instrumentation_key = azurerm_application_insights.application_insights.instrumentation_key

  cors_allowed_origins     = ["https://${local.fqdn_integration}"]
  sticky_app_setting_names = ["OpenApi__HostNames"]

  custom_app_settings = {
    CONNECTION_STRING                  = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=ConnectionString)"
    AES_KEY                            = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=EncryptionAesKey)"
    STORAGE_ACCOUNT_KEY                = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=PublicStorageKey)"
    STORAGE_ACCOUNT_NAME               = module.public_storage.name
    STORAGE_NOTIFICHE                  = "notifiche"
    STORAGE_REL                        = "relrighe"
    STORAGE_REL_DOWNLOAD               = "reldownload"
    STORAGE_CONTESTAZIONI              = "contestazioni"
    STORAGE_CUSTOM_HOSTNAME            = "https://${local.fqdn_storage}"
    StorageDocumenti__ConnectionString = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=RelStorageConnectionString)"
    StorageDocumenti__DocumentiFolder  = "documenti"

    OpenApi__DocDescription = "API documentation Portale Fatturazione."
    OpenApi__DocTitle       = "Portale Fatturazione API"
    OpenApi__DocVersion     = "v1"
    OpenApi__HostNames      = "https://${local.fqdn_integration}/api"

    StorageContestazioni__AccountName       = module.public_storage.name
    StorageContestazioni__AccountKey        = "@Microsoft.KeyVault(VaultName=${data.azurerm_key_vault.app.name};SecretName=PublicStorageKey)"
    StorageContestazioni__BlobContainerName = "contestazioni"
    StorageContestazioni__CustomDns         = "https://${local.fqdn_storage}"
  }

  app_staging_slot_enabled = var.app_staging_slot_enabled

  tags = var.tags
}

# allow function apps to pull secrets from kv
resource "azurerm_key_vault_access_policy" "api_func_get_secrets" {
  key_vault_id       = data.azurerm_key_vault.app.id
  tenant_id          = data.azurerm_client_config.current.tenant_id
  object_id          = module.api_func.principal_id
  secret_permissions = ["Get"]
}

resource "azurerm_key_vault_access_policy" "integration_func_get_secrets" {
  key_vault_id       = data.azurerm_key_vault.app.id
  tenant_id          = data.azurerm_client_config.current.tenant_id
  object_id          = module.integration_func.principal_id
  secret_permissions = ["Get"]
}

resource "azurerm_key_vault_access_policy" "integration_staging_func_get_secrets" {
  count = var.app_staging_slot_enabled ? 1 : 0

  key_vault_id       = data.azurerm_key_vault.app.id
  tenant_id          = data.azurerm_client_config.current.tenant_id
  object_id          = module.integration_func.staging_principal_id
  secret_permissions = ["Get"]
}
