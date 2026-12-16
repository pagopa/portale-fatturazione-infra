#
# general
#
env_short      = "u"
env            = "uat"
prefix         = "fat"
adgroup_prefix = "fatturazione"

tags = {
  CreatedBy   = "Terraform"
  Environment = "UAT"
  Owner       = "PagoPA ICT"
  Source      = "https://github.com/pagopa/portale-fatturazione-infra"
  CostCenter  = "TS230 - PagoPA ICT"
}

#
# dns
#
dns_zone_portalefatturazione_prefix = "uat.portalefatturazione"

#
# appgateway
#
agw_sku         = "Standard_v2"
agw_waf_enabled = false

#
# appservice
#
app_plan_sku_name = "P0v3"

#
# azure sql
#
sql_database_sku_name    = "HS_S_Gen5_4"
sql_database_max_size_gb = null # hyperscale

sql_database_backup_retention_days = 7
sql_database_ltr_monthly_retention = null
sql_database_ltr_yearly_retention  = null

#
# storage
#
storage_sa_rule_ips = [
  "18.159.227.69",
  "18.192.147.151",
  "3.126.198.129",
  "63.184.191.90", # dl
  "63.184.95.69",  # dl
  "63.189.21.104", # dl

  "93.42.64.143" # unknown ip
]

storage_sap_rule_ips = [
  "18.193.21.232",
  "18.197.134.65",
  "18.198.196.89",
  "3.65.9.91",
  "3.66.249.150",
  "3.67.182.154",
  "3.67.255.232",
  "3.68.44.236",
  "52.29.190.137",
  "93.42.64.143",
  "93.63.219.230",
]

storage_dls_rule_ips = [
  "18.159.227.69",  # dl
  "18.192.147.151", # dl
  "3.126.198.129",  # dl
  "63.184.191.90",  # dl
  "63.184.95.69",   # dl
  "63.189.21.104",  # dl
]

crm_storage_id = "/subscriptions/57cfa745-48f4-4ad8-91ab-fb63aebc57ec/resourceGroups/crm-u-data-rg/providers/Microsoft.Storage/storageAccounts/crmudatast"

#
# synapse
#
syn_spark_version = "3.5"

#
# feature flags
#
function_app_integration_enabled = true
grafana_enabled                  = false

#
# integration
#
send_api_url = "https://api.uat.notifichedigitali.it"
