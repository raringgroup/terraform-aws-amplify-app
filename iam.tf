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
##  iam.tf
##
##  IAM roles, policies and related resources.
## ----------------------------------------------------------------------------

#------------------------------------------------------------------------------
# Context
#------------------------------------------------------------------------------
module "iam_context" {
  # Modified from upstream: uses the Raring Group context module instead of the upstream registry module.
  source     = "git::https://github.com/raringgroup/terraform-null-context.git?ref=v0.1.0"
  context    = module.context.self
  attributes = ["role"]
  enabled    = module.context.enabled && var.enable_iam_service_role
}


#------------------------------------------------------------------------------
# IAM
#------------------------------------------------------------------------------
data "aws_iam_policy_document" "amplify_assume_role" {
  count = module.iam_context.enabled ? 1 : 0
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["amplify.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "default" {
  count = module.iam_context.enabled ? 1 : 0

  assume_role_policy  = join("", data.aws_iam_policy_document.amplify_assume_role.*.json)
  managed_policy_arns = ["arn:aws:iam::aws:policy/AdministratorAccess"]
  name                = module.iam_context.id
  tags                = module.iam_context.tags
}

