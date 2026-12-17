mock_provider "mongodbatlas" {}

variables {
  org_owner_id = "000000000000000000000001"
}

run "create_new_org_with_pak" {
  command = plan

  module {
    source = "./modules/create"
  }

  providers = {
    mongodbatlas             = mongodbatlas
    mongodbatlas.org_creator = mongodbatlas
  }

  variables {
    name        = "test-org"
    credentials = { type = "API_KEY", description = "org key" }
  }

  assert {
    condition     = mongodbatlas_organization.this.name == "test-org"
    error_message = "Organization name should match."
  }

  assert {
    condition     = mongodbatlas_organization.this.multi_factor_auth_required == true
    error_message = "multi_factor_auth_required should default to true when organization_settings is null."
  }

  assert {
    condition     = mongodbatlas_organization.this.restrict_employee_access == true
    error_message = "restrict_employee_access should default to true when organization_settings is null."
  }

  assert {
    condition     = length(mongodbatlas_organization.this.custom_session_timeouts) == 0
    error_message = "custom_session_timeouts should not render a block when organization_settings is null."
  }

  assert {
    condition     = mongodbatlas_organization.this.description == "org key"
    error_message = "description should be set when credentials.type is API_KEY."
  }

  assert {
    condition     = mongodbatlas_organization.this.role_names == toset(["ORG_OWNER"])
    error_message = "role_names should default to ORG_OWNER when credentials.type is API_KEY."
  }

  assert {
    condition     = output.resource_policy_ids == {}
    error_message = "resource_policy_ids should be empty when resource_policies is not set."
  }
}

run "create_new_org_with_sa" {
  command = plan

  module {
    source = "./modules/create"
  }

  providers = {
    mongodbatlas             = mongodbatlas
    mongodbatlas.org_creator = mongodbatlas
  }

  variables {
    name        = "test-org-sa"
    credentials = { type = "SERVICE_ACCOUNT" }
  }

  assert {
    condition     = mongodbatlas_organization.this.description == null
    error_message = "description should be null when credentials.type is SERVICE_ACCOUNT."
  }

  assert {
    condition     = mongodbatlas_organization.this.role_names == null
    error_message = "role_names should be null when credentials.type is SERVICE_ACCOUNT."
  }

  assert {
    condition     = output.resource_policy_ids == {}
    error_message = "resource_policy_ids should be empty when resource_policies is not set."
  }
}

run "create_org_with_sa_custom_name" {
  command = plan

  module {
    source = "./modules/create"
  }

  providers = {
    mongodbatlas             = mongodbatlas
    mongodbatlas.org_creator = mongodbatlas
  }

  variables {
    name = "test-org-custom-sa"
    credentials = {
      type        = "SERVICE_ACCOUNT"
      name        = "custom-sa-name"
      description = "custom service account"
    }
  }

  assert {
    condition     = mongodbatlas_organization.this.name == "test-org-custom-sa"
    error_message = "Organization name should match."
  }

  assert {
    condition     = output.resource_policy_ids == {}
    error_message = "resource_policy_ids should be empty when resource_policies is not set."
  }
}

run "create_org_with_api_key" {
  command = plan

  module {
    source = "./modules/create"
  }

  providers = {
    mongodbatlas             = mongodbatlas
    mongodbatlas.org_creator = mongodbatlas
  }

  variables {
    name = "test-org-pak"
    credentials = {
      type        = "API_KEY"
      description = "programmatic API key"
      roles       = ["ORG_OWNER"]
    }
  }

  assert {
    condition     = mongodbatlas_organization.this.description == "programmatic API key"
    error_message = "description should be set when credentials.type is API_KEY."
  }

  assert {
    condition     = mongodbatlas_organization.this.role_names == toset(["ORG_OWNER"])
    error_message = "role_names should be set when credentials.type is API_KEY."
  }

  assert {
    condition     = output.resource_policy_ids == {}
    error_message = "resource_policy_ids should be empty when resource_policies is not set."
  }
}

run "create_org_with_settings" {
  command = plan

  module {
    source = "./modules/create"
  }

  providers = {
    mongodbatlas             = mongodbatlas
    mongodbatlas.org_creator = mongodbatlas
  }

  variables {
    name        = "test-org-full"
    credentials = { type = "API_KEY", description = "org key" }
    organization_settings = {
      api_access_list_required   = true
      multi_factor_auth_required = true
      restrict_employee_access   = true
      gen_ai_features_enabled    = false
      security_contact           = "security@example.com"
      operations_contact         = "ops@example.com"
      custom_session_timeouts = {
        absolute_session_timeout_in_seconds = 7200
        idle_session_timeout_in_seconds     = 600
      }
    }
  }

  assert {
    condition     = mongodbatlas_organization.this.api_access_list_required == true
    error_message = "api_access_list_required should be true."
  }

  assert {
    condition     = mongodbatlas_organization.this.multi_factor_auth_required == true
    error_message = "multi_factor_auth_required should be true."
  }

  assert {
    condition     = mongodbatlas_organization.this.restrict_employee_access == true
    error_message = "restrict_employee_access should be true."
  }

  assert {
    condition     = mongodbatlas_organization.this.security_contact == "security@example.com"
    error_message = "security_contact should be security@example.com."
  }

  assert {
    condition     = mongodbatlas_organization.this.operations_contact == "ops@example.com"
    error_message = "operations_contact should be ops@example.com."
  }

  assert {
    condition     = mongodbatlas_organization.this.custom_session_timeouts[0].absolute_session_timeout_in_seconds == 7200
    error_message = "absolute_session_timeout_in_seconds should be 7200."
  }

  assert {
    condition     = mongodbatlas_organization.this.custom_session_timeouts[0].idle_session_timeout_in_seconds == 600
    error_message = "idle_session_timeout_in_seconds should be 600."
  }

  assert {
    condition     = output.resource_policy_ids == {}
    error_message = "resource_policy_ids should be empty when resource_policies is not set."
  }
}

run "create_org_with_empty_custom_session_timeouts" {
  command = plan

  module {
    source = "./modules/create"
  }

  providers = {
    mongodbatlas             = mongodbatlas
    mongodbatlas.org_creator = mongodbatlas
  }

  variables {
    name                  = "test-org-empty-timeouts"
    credentials           = { type = "API_KEY", description = "org key" }
    organization_settings = { custom_session_timeouts = {} }
  }

  assert {
    condition     = length(mongodbatlas_organization.this.custom_session_timeouts) == 1
    error_message = "An empty custom_session_timeouts object should render one empty block."
  }

  assert {
    condition     = mongodbatlas_organization.this.custom_session_timeouts[0].absolute_session_timeout_in_seconds == null && mongodbatlas_organization.this.custom_session_timeouts[0].idle_session_timeout_in_seconds == null
    error_message = "Both timeouts should be null in an empty custom_session_timeouts block."
  }
}

run "plan_with_only_name_for_import" {
  command = plan

  module {
    source = "./modules/create"
  }

  providers = {
    mongodbatlas             = mongodbatlas
    mongodbatlas.org_creator = mongodbatlas
  }

  variables {
    org_owner_id = null
    name         = "imported-org"
    credentials  = null
    resource_policies = {
      block_wildcard_ip          = true
      require_maintenance_window = true
      restrict_vpc_peering_mods  = true
      cluster_tier_limits = {
        min = "M10"
        max = "M40"
      }
    }
  }

  assert {
    condition     = mongodbatlas_organization.this.name == "imported-org"
    error_message = "Organization name should match when only name is provided (import scenario)."
  }

  assert {
    condition     = mongodbatlas_organization.this.org_owner_id == null
    error_message = "org_owner_id should be null in import-mode runs."
  }

  assert {
    condition     = mongodbatlas_organization.this.description == null
    error_message = "description should be null when credentials is null in import-mode runs."
  }

  assert {
    condition     = length(module.resource_policy) == 1
    error_message = "resource_policy submodule should be enabled when import-mode resource_policies is set."
  }

  assert {
    condition     = contains(keys(output.resource_policy_ids), "cluster_tier_limits")
    error_message = "resource_policy_ids should include cluster_tier_limits when import-mode resource_policies is set."
  }
}
