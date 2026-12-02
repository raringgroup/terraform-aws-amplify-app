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
##  examples/hello-world/site.tf
##
##  S3 bucket that the Amplify app reads from.
## ----------------------------------------------------------------------------

resource "aws_s3_bucket" "site" {
  count = module.context.enabled ? 1 : 0

  bucket = module.context.id
  tags   = module.context.tags
}

resource "aws_s3_bucket_ownership_controls" "site" {
  count = module.context.enabled ? 1 : 0

  bucket = one(aws_s3_bucket.site[*].id)

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "site" {
  count = module.context.enabled ? 1 : 0

  bucket                  = one(aws_s3_bucket.site[*].id)
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
