resource "mongodbatlas_organization" "this" {
  provider = mongodbatlas.org_creator

  name                         = var.name
  org_owner_id                 = var.org_owner_id
  description                  = try(var.credentials.type, null) == "API_KEY" ? coalesce(var.credentials.description, "API key for ${var.name}") : null
  role_names                   = try(var.credentials.type, null) == "API_KEY" ? var.credentials.roles : null
  federation_settings_id       = var.federation_settings_id
  api_access_list_required     = var.organization_settings != null ? var.organization_settings.api_access_list_required : null
  multi_factor_auth_required   = var.organization_settings != null ? var.organization_settings.multi_factor_auth_required : true
  restrict_employee_access     = var.organization_settings != null ? var.organization_settings.restrict_employee_access : true
  gen_ai_features_enabled      = var.organization_settings != null ? var.organization_settings.gen_ai_features_enabled : null
  security_contact             = var.organization_settings != null ? var.organization_settings.security_contact : null
  operations_contact           = var.organization_settings != null ? var.organization_settings.operations_contact : null
  skip_default_alerts_settings = var.skip_default_alerts_settings

  dynamic "custom_session_timeouts" {
    for_each = try(var.organization_settings.custom_session_timeouts, null) != null ? [var.organization_settings.custom_session_timeouts] : []
    content {
      absolute_session_timeout_in_seconds = custom_session_timeouts.value.absolute_session_timeout_in_seconds
      idle_session_timeout_in_seconds     = custom_session_timeouts.value.idle_session_timeout_in_seconds
    }
  }

  dynamic "service_account" {
    for_each = try(var.credentials.type, null) == "SERVICE_ACCOUNT" ? [1] : []
    content {
      name                       = coalesce(var.credentials.name, var.name)
      description                = coalesce(var.credentials.description, "Service account for ${var.name}")
      roles                      = var.credentials.roles
      secret_expires_after_hours = var.credentials.secret_expires_after_hours
    }
  }

}

module "resource_policy" {
  source = "../resource_policy"
  count  = var.resource_policies != null ? 1 : 0

  org_id                         = mongodbatlas_organization.this.org_id
  block_wildcard_ip              = var.resource_policies.block_wildcard_ip
  require_maintenance_window     = var.resource_policies.require_maintenance_window
  cluster_tier_limits            = var.resource_policies.cluster_tier_limits
  allowed_cloud_providers        = var.resource_policies.allowed_cloud_providers
  allowed_regions                = var.resource_policies.allowed_regions
  restrict_private_endpoint_mods = var.resource_policies.restrict_private_endpoint_mods
  restrict_vpc_peering_mods      = var.resource_policies.restrict_vpc_peering_mods
  restrict_ip_access_list_mods   = var.resource_policies.restrict_ip_access_list_mods
  tls_ciphers                    = var.resource_policies.tls_ciphers
}
