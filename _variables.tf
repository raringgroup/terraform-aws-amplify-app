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
##  _variables.tf
##
##  Input variables.
## ----------------------------------------------------------------------------

#------------------------------------------------------------------------------
# Application
#------------------------------------------------------------------------------
variable "platform" {
  type        = string
  default     = "WEB"
  description = "Platform for the Amplify app. `WEB` for static sites and single page apps, `WEB_COMPUTE` for server-side rendered apps (for example Next.js). Cannot be changed after the app is created."

  validation {
    condition     = contains(["WEB", "WEB_COMPUTE"], var.platform)
    error_message = "platform must be WEB or WEB_COMPUTE."
  }
}

variable "description" {
  type        = string
  default     = null
  description = "(Optional) Description for the Amplify app. Defaults to a description naming the repository."
}

variable "build_spec" {
  type        = string
  default     = ""
  description = "(Optional) The build specification (build spec) for the Amplify app. When empty, Amplify uses the amplify.yml in the repository."
}

variable "custom_headers" {
  type        = string
  default     = null
  description = "(Optional) YAML document of custom HTTP headers for the Amplify app (the customHttp.yml format)."
}

variable "environment_variables" {
  type        = map(string)
  default     = {}
  description = "(Optional) Environment variables for the Amplify app."
}

variable "enable_branch_auto_build" {
  type        = bool
  default     = true
  description = "(Optional) Whether to build branches automatically when commits are pushed."
}

variable "custom_rules" {
  type = list(object({
    source    = string           # Required
    target    = string           # Required
    status    = optional(string) # Can be null
    condition = optional(string) # Can be null
  }))
  default     = []
  description = "(Optional) Custom rewrite and redirect rules for the Amplify app."
}

variable "cache_config_type" {
  type        = string
  default     = null
  description = "(Optional) CDN cache configuration for `WEB_COMPUTE` apps. Valid values: `AMPLIFY_MANAGED`, `AMPLIFY_MANAGED_NO_COOKIES`. Ignored for `WEB` apps."

  validation {
    condition     = var.cache_config_type == null ? true : contains(["AMPLIFY_MANAGED", "AMPLIFY_MANAGED_NO_COOKIES"], var.cache_config_type)
    error_message = "cache_config_type must be null, AMPLIFY_MANAGED or AMPLIFY_MANAGED_NO_COOKIES."
  }
}

#------------------------------------------------------------------------------
# Source repository
#------------------------------------------------------------------------------
variable "github_organization" {
  type        = string
  default     = null
  description = "The GitHub organization or user where the repo lives. Not needed when `repository_url` is set."
}

variable "github_repo" {
  type        = string
  default     = null
  description = "The name of the repo that the Amplify app is created around. Not needed when `repository_url` is set."
}

variable "repository_url" {
  type        = string
  default     = null
  description = "(Optional) Full URL of the source repository. Overrides `github_organization` and `github_repo`."
}

variable "github_access_token" {
  type        = string
  default     = null
  sensitive   = true
  description = "(Optional) Personal access token for the source repository. It is used to create a webhook and a read-only deploy key, and is not stored."
}

variable "oauth_token" {
  type        = string
  default     = null
  sensitive   = true
  description = "(Optional) OAuth token for the source repository (Bitbucket or GitLab). Use `github_access_token` for GitHub."
}

#------------------------------------------------------------------------------
# Branches
#------------------------------------------------------------------------------
variable "branch_configuration" {
  type = map(object({
    create_webhook                = optional(bool, false)
    enable_environment            = optional(bool, false)
    enable_auto_build             = optional(bool, true)
    enable_performance_mode       = optional(bool, false)
    enable_pull_request_preview   = optional(bool, false)
    enable_basic_auth             = optional(bool, false)
    enable_notification           = optional(bool, false)
    environment_variables         = optional(map(string), {})
    framework                     = optional(string)
    stage                         = optional(string, "DEVELOPMENT") # PRODUCTION, BETA, DEVELOPMENT, EXPERIMENTAL, PULL_REQUEST
    domain_name_prefix            = optional(string)                # Defaults to the branch name. Use "" for the root domain.
    description                   = optional(string)
    ttl                           = optional(string)
    pull_request_environment_name = optional(string)
  }))
  default = {
    master = {
      create_webhook          = true
      enable_performance_mode = true
      stage                   = "PRODUCTION"
      domain_name_prefix      = "www"
    }
    develop = {
      create_webhook     = true
      stage              = "DEVELOPMENT"
      domain_name_prefix = "www-develop"
    }
  }
  description = "(Optional) Branches to monitor and configure, keyed by branch name."

  validation {
    condition     = alltrue([for b in values(var.branch_configuration) : contains(["PRODUCTION", "BETA", "DEVELOPMENT", "EXPERIMENTAL", "PULL_REQUEST"], b.stage)])
    error_message = "Each branch stage must be PRODUCTION, BETA, DEVELOPMENT, EXPERIMENTAL or PULL_REQUEST."
  }
}

variable "enable_auto_branch_creation" {
  type        = bool
  default     = false
  description = "(Optional) Enables automated branch creation (and deletion) for the Amplify app."
}

variable "auto_branch_creation_patterns" {
  type        = list(string)
  default     = ["*", "*/**"]
  description = "(Optional) Automated branch creation glob patterns."
}

variable "auto_branch_stage" {
  type        = string
  default     = "PULL_REQUEST"
  description = "(Optional) Stage for automatically created branches. Valid values: PRODUCTION, BETA, DEVELOPMENT, EXPERIMENTAL, PULL_REQUEST."
}

variable "trigger_initial_build" {
  type        = bool
  default     = true
  description = "(Optional) Trigger a build for each branch with `create_webhook = true` right after the webhook is created. Uses `curl` on the machine that runs Terraform."
}

#------------------------------------------------------------------------------
# Basic authentication
#------------------------------------------------------------------------------
variable "enable_basic_auth" {
  type        = bool
  default     = false
  description = "(Optional) Enable basic authorization for the Amplify app."
}

variable "basic_auth_username" {
  type        = string
  default     = null
  description = "(Optional) Username for basic authorization. Required when basic auth is enabled on the app or any branch."
}

variable "basic_auth_password" {
  type        = string
  default     = null
  sensitive   = true
  description = "(Optional) Password for basic authorization. Required when basic auth is enabled on the app or any branch."
}

#------------------------------------------------------------------------------
# IAM
#------------------------------------------------------------------------------
variable "enable_iam_service_role" {
  type        = bool
  default     = false
  description = "(Optional) Create an IAM service role for the Amplify app (used by the build to deploy backend resources)."
}

variable "iam_service_role_arn" {
  type        = string
  default     = null
  description = "(Optional) ARN of an existing IAM service role to use. Takes precedence over `enable_iam_service_role`."
}

variable "iam_service_role_policy_arns" {
  type        = list(string)
  default     = ["arn:aws:iam::aws:policy/AdministratorAccess"]
  description = "(Optional) Managed policy ARNs attached to the created service role. The default grants full access, as the module has always done; narrow it for production."
}

variable "iam_permissions_boundary" {
  type        = string
  default     = null
  description = "(Optional) Permissions boundary ARN for the created IAM roles."
}

variable "enable_compute_role" {
  type        = bool
  default     = false
  description = "(Optional) Create an IAM compute role for a `WEB_COMPUTE` app (the role the server-side rendering runtime assumes)."
}

variable "compute_role_arn" {
  type        = string
  default     = null
  description = "(Optional) ARN of an existing compute role for a `WEB_COMPUTE` app. Takes precedence over `enable_compute_role`."
}

variable "compute_role_policy_arns" {
  type        = list(string)
  default     = []
  description = "(Optional) Managed policy ARNs attached to the created compute role."
}

#------------------------------------------------------------------------------
# Domains
#------------------------------------------------------------------------------
variable "additional_domain_names" {
  type        = set(string)
  default     = []
  description = "(Optional) Additional domain names to associate with the Amplify app."
}

variable "enable_auto_sub_domain" {
  type        = bool
  default     = false
  description = "(Optional) Automatically create subdomains for newly connected branches."
}

variable "wait_for_domain_verification" {
  type        = bool
  default     = false
  description = "(Optional) Wait for the domain association to be verified before finishing."
}

variable "certificate_type" {
  type        = string
  default     = null
  description = "(Optional) Certificate type for the domain associations. Valid values: `AMPLIFY_MANAGED`, `CUSTOM`. When null, Amplify uses its managed certificate."

  validation {
    condition     = var.certificate_type == null ? true : contains(["AMPLIFY_MANAGED", "CUSTOM"], var.certificate_type)
    error_message = "certificate_type must be null, AMPLIFY_MANAGED or CUSTOM."
  }
}

variable "custom_certificate_arn" {
  type        = string
  default     = null
  description = "(Optional) ACM certificate ARN (in us-east-1) used when `certificate_type` is `CUSTOM`."
}
