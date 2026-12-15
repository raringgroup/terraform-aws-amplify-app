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
##  examples/complete/main.tf
##
##  Static single page app on the WEB platform with two branches, a custom domain, basic auth on develop and SPA rewrite rules.
## ----------------------------------------------------------------------------

module "amplify" {
  source = "../.."

  context = module.context.self

  platform    = "WEB"
  description = "Single page app"

  github_organization = var.github_organization
  github_repo         = var.github_repo
  github_access_token = var.github_access_token

  build_spec = <<-EOT
    version: 1
    frontend:
      phases:
        preBuild:
          commands:
            - npm ci
        build:
          commands:
            - npm run build
      artifacts:
        baseDirectory: dist
        files:
          - '**/*'
      cache:
        paths:
          - node_modules/**/*
  EOT

  branch_configuration = {
    main = {
      create_webhook          = true
      enable_performance_mode = true
      stage                   = "PRODUCTION"
      domain_name_prefix      = "www"
    }
    develop = {
      create_webhook              = true
      enable_basic_auth           = true
      enable_pull_request_preview = true
      stage                       = "DEVELOPMENT"
      domain_name_prefix          = "develop"
    }
  }

  basic_auth_username = "acme"
  basic_auth_password = "change-me"

  custom_rules = [
    {
      source = "</^[^.]+$|\\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|ttf|map|json)$)([^.]+$)/>"
      target = "/"
      status = "200"
    }
  ]
}
