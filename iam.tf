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
# Locals
#------------------------------------------------------------------------------
locals {
  create_service_role = module.context.enabled && var.enable_iam_service_role && var.iam_service_role_arn == null
  create_compute_role = module.context.enabled && var.platform == "WEB_COMPUTE" && var.enable_compute_role && var.compute_role_arn == null

  service_role_arn = var.iam_service_role_arn != null ? var.iam_service_role_arn : one(aws_iam_role.default[*].arn)
  compute_role_arn = var.platform != "WEB_COMPUTE" ? null : (var.compute_role_arn != null ? var.compute_role_arn : one(aws_iam_role.compute[*].arn))
}


#------------------------------------------------------------------------------
# Context
#------------------------------------------------------------------------------
module "iam_context" {
  source  = "RaringGroup/context/null"
  version = "1.0.0"

  context    = module.context.self
  attributes = ["role"]
  enabled    = local.create_service_role
}

module "compute_context" {
  source  = "RaringGroup/context/null"
  version = "1.0.0"

  context    = module.context.self
  attributes = ["compute"]
  enabled    = local.create_compute_role
}


#------------------------------------------------------------------------------
# Assume role policy (shared by both roles)
#------------------------------------------------------------------------------
data "aws_iam_policy_document" "amplify_assume_role" {
  count = local.create_service_role || local.create_compute_role ? 1 : 0

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["amplify.amazonaws.com"]
    }
  }
}


#------------------------------------------------------------------------------
# Service role
#------------------------------------------------------------------------------
resource "aws_iam_role" "default" {
  count = local.create_service_role ? 1 : 0

  assume_role_policy   = data.aws_iam_policy_document.amplify_assume_role[0].json
  name                 = module.iam_context.id
  permissions_boundary = var.iam_permissions_boundary
  tags                 = module.iam_context.tags
}

resource "aws_iam_role_policy_attachment" "default" {
  for_each = local.create_service_role ? toset(var.iam_service_role_policy_arns) : toset([])

  role       = aws_iam_role.default[0].name
  policy_arn = each.value
}


#------------------------------------------------------------------------------
# Compute role (WEB_COMPUTE apps)
#------------------------------------------------------------------------------
resource "aws_iam_role" "compute" {
  count = local.create_compute_role ? 1 : 0

  assume_role_policy   = data.aws_iam_policy_document.amplify_assume_role[0].json
  name                 = module.compute_context.id
  permissions_boundary = var.iam_permissions_boundary
  tags                 = module.compute_context.tags
}

resource "aws_iam_role_policy_attachment" "compute" {
  for_each = local.create_compute_role ? toset(var.compute_role_policy_arns) : toset([])

  role       = aws_iam_role.compute[0].name
  policy_arn = each.value
}
