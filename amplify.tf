## ----------------------------------------------------------------------------
## Copyright 2026 Raring Group LLC
##
## Licensed under the Apache License, Version 2.0 (the "License");
## you may not use this file except in compliance with the License.
## You may obtain a copy of the License at
##
##     http://www.apache.org/licenses/LICENSE-2.0
##
## Unless required by applicable law or agreed to in writing, software
## distributed under the License is distributed on an "AS IS" BASIS,
## WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
## See the License for the specific language governing permissions and
## limitations under the License.
## ----------------------------------------------------------------------------
##
##  amplify.tf
##
##  Amplify app, branches, domain association and webhooks.
## ----------------------------------------------------------------------------

#------------------------------------------------------------------------------
# Locals
#------------------------------------------------------------------------------
locals {
  enabled = module.context.enabled

  basic_auth_creds = var.basic_auth_username != null && var.basic_auth_password != null ? base64encode("${var.basic_auth_username}:${var.basic_auth_password}") : null

  repository  = var.repository_url != null ? var.repository_url : (var.github_organization != null && var.github_repo != null ? "https://github.com/${var.github_organization}/${var.github_repo}" : null)
  description = var.description != null ? var.description : (local.repository != null ? "Amplify app for the ${local.repository} project." : null)

  backends = { for name, branch in var.branch_configuration : name => name if branch.enable_environment }
  webhooks = { for name, branch in var.branch_configuration : name => name if branch.create_webhook }

  sub_domains = { for name, branch in var.branch_configuration : name => branch.domain_name_prefix != null ? branch.domain_name_prefix : name }
}


#------------------------------------------------------------------------------
# Context
#------------------------------------------------------------------------------
module "branch_context" {
  for_each = local.enabled ? var.branch_configuration : {}

  source  = "RaringGroup/context/null"
  version = "1.0.0"

  context    = module.context.self
  attributes = [each.key]
}


#------------------------------------------------------------------------------
# Amplify Application
#------------------------------------------------------------------------------
resource "aws_amplify_app" "default" {
  count = local.enabled ? 1 : 0

  name                        = module.context.id
  description                 = local.description
  platform                    = var.platform
  repository                  = local.repository
  access_token                = var.github_access_token
  oauth_token                 = var.oauth_token
  basic_auth_credentials      = local.basic_auth_creds
  build_spec                  = var.build_spec != "" ? var.build_spec : null
  custom_headers              = var.custom_headers
  enable_basic_auth           = var.enable_basic_auth
  enable_branch_auto_build    = var.enable_branch_auto_build
  enable_auto_branch_creation = var.enable_auto_branch_creation
  enable_branch_auto_deletion = var.enable_auto_branch_creation
  environment_variables       = var.environment_variables
  iam_service_role_arn        = local.service_role_arn
  compute_role_arn            = local.compute_role_arn
  tags                        = module.context.tags

  auto_branch_creation_patterns = var.enable_auto_branch_creation ? var.auto_branch_creation_patterns : null

  dynamic "auto_branch_creation_config" {
    for_each = var.enable_auto_branch_creation ? [1] : []

    content {
      basic_auth_credentials      = local.basic_auth_creds
      build_spec                  = var.build_spec != "" ? var.build_spec : null
      enable_auto_build           = true
      enable_basic_auth           = var.enable_basic_auth
      enable_performance_mode     = false
      enable_pull_request_preview = true
      environment_variables       = var.environment_variables
      stage                       = var.auto_branch_stage
    }
  }

  dynamic "cache_config" {
    for_each = var.platform == "WEB_COMPUTE" && var.cache_config_type != null ? [1] : []

    content {
      type = var.cache_config_type
    }
  }

  dynamic "custom_rule" {
    for_each = var.custom_rules
    iterator = rule

    content {
      source    = rule.value.source
      target    = rule.value.target
      status    = rule.value.status
      condition = rule.value.condition
    }
  }

  lifecycle {
    precondition {
      condition     = local.repository != null || var.github_access_token == null && var.oauth_token == null
      error_message = "Set repository_url, or github_organization and github_repo, when an access or OAuth token is given."
    }

    precondition {
      condition     = !(var.enable_basic_auth || anytrue([for b in values(var.branch_configuration) : b.enable_basic_auth])) || local.basic_auth_creds != null
      error_message = "basic_auth_username and basic_auth_password are required when basic auth is enabled."
    }
  }
}


#------------------------------------------------------------------------------
# Amplify Deployment Branches
#------------------------------------------------------------------------------
resource "aws_amplify_backend_environment" "default" {
  for_each = local.enabled ? local.backends : {}

  app_id           = aws_amplify_app.default[0].id
  environment_name = each.key
}

resource "aws_amplify_branch" "default" {
  for_each = local.enabled ? var.branch_configuration : {}

  app_id                        = aws_amplify_app.default[0].id
  branch_name                   = each.key
  display_name                  = module.branch_context[each.key].id
  description                   = each.value.description
  backend_environment_arn       = each.value.enable_environment ? aws_amplify_backend_environment.default[each.key].arn : null
  basic_auth_credentials        = local.basic_auth_creds
  enable_auto_build             = each.value.enable_auto_build
  enable_basic_auth             = each.value.enable_basic_auth
  enable_notification           = each.value.enable_notification
  enable_performance_mode       = each.value.enable_performance_mode
  enable_pull_request_preview   = each.value.enable_pull_request_preview
  environment_variables         = each.value.environment_variables
  framework                     = each.value.framework
  pull_request_environment_name = each.value.pull_request_environment_name
  stage                         = each.value.stage
  ttl                           = each.value.ttl
  tags                          = module.branch_context[each.key].tags

  lifecycle {
    ignore_changes = [framework]
  }
}


#------------------------------------------------------------------------------
# Amplify Domain Name Association
#------------------------------------------------------------------------------
resource "aws_amplify_domain_association" "default" {
  count = local.enabled && module.context.domain_name != null && module.context.domain_name != "" ? 1 : 0

  app_id                 = aws_amplify_app.default[0].id
  domain_name            = module.context.domain_name
  enable_auto_sub_domain = var.enable_auto_sub_domain
  wait_for_verification  = var.wait_for_domain_verification

  dynamic "certificate_settings" {
    for_each = var.certificate_type != null ? [1] : []

    content {
      type                   = var.certificate_type
      custom_certificate_arn = var.certificate_type == "CUSTOM" ? var.custom_certificate_arn : null
    }
  }

  dynamic "sub_domain" {
    for_each = local.sub_domains
    iterator = branch

    content {
      branch_name = aws_amplify_branch.default[branch.key].branch_name
      prefix      = branch.value
    }
  }
}

resource "aws_amplify_domain_association" "additional" {
  for_each = local.enabled ? var.additional_domain_names : toset([])

  app_id                 = aws_amplify_app.default[0].id
  domain_name            = each.key
  enable_auto_sub_domain = var.enable_auto_sub_domain
  wait_for_verification  = var.wait_for_domain_verification

  dynamic "certificate_settings" {
    for_each = var.certificate_type != null ? [1] : []

    content {
      type                   = var.certificate_type
      custom_certificate_arn = var.certificate_type == "CUSTOM" ? var.custom_certificate_arn : null
    }
  }

  dynamic "sub_domain" {
    for_each = local.sub_domains
    iterator = branch

    content {
      branch_name = aws_amplify_branch.default[branch.key].branch_name
      prefix      = branch.value
    }
  }
}


#------------------------------------------------------------------------------
# Amplify Webhooks
#------------------------------------------------------------------------------
resource "aws_amplify_webhook" "default" {
  for_each = local.enabled ? local.webhooks : {}

  app_id      = aws_amplify_app.default[0].id
  branch_name = aws_amplify_branch.default[each.key].branch_name
  description = "trigger-${each.key}"
}

resource "null_resource" "default" {
  for_each = local.enabled && var.trigger_initial_build ? local.webhooks : {}

  depends_on = [aws_amplify_webhook.default]

  provisioner "local-exec" {
    command = "curl -X POST -d {} '${aws_amplify_webhook.default[each.key].url}&operation=startbuild' -H 'Content-Type:application/json'"
  }
}
