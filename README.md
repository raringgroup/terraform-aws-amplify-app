# terraform-aws-amplify-app

Terraform module that creates an [AWS Amplify](https://docs.aws.amazon.com/amplify/latest/userguide/welcome.html) app for static sites and single page apps (`WEB`) or server-side rendered apps (`WEB_COMPUTE`), with branches, backend environments, webhooks, custom domains, basic auth and optional IAM roles.

Part of the [Raring Group](https://github.com/raringgroup) Terraform module library.

## What it manages

- The Amplify app (`aws_amplify_app`): platform, repository connection, build spec, custom headers, environment variables, rewrite and redirect rules, automatic branch creation, CDN cache configuration (`WEB_COMPUTE`).
- Branches (`aws_amplify_branch`) from `branch_configuration`, with optional backend environments, pull request previews, performance mode, notifications and per-branch basic auth.
- Webhooks (`aws_amplify_webhook`) per branch, and an optional first build triggered through the webhook.
- Domain associations (`aws_amplify_domain_association`) for the context `domain_name` and `additional_domain_names`, with a sub domain per branch, automatic sub domains and a managed or custom certificate.
- IAM: an optional service role for builds and an optional compute role for `WEB_COMPUTE` runtimes, or the ARNs of roles you already have.

## Usage

Static site or single page app (`platform` defaults to `WEB`):

```hcl
module "amplify" {
  source = "git::https://github.com/raringgroup/terraform-aws-amplify-app.git?ref=v0.2.0"

  context = module.context.self

  platform = "WEB"

  github_organization = "acme"
  github_repo         = "acme-web"
  github_access_token = var.github_access_token

  branch_configuration = {
    main = {
      create_webhook     = true
      stage              = "PRODUCTION"
      domain_name_prefix = "www"
    }
  }
}
```

Server-side rendered app:

```hcl
module "amplify" {
  source = "git::https://github.com/raringgroup/terraform-aws-amplify-app.git?ref=v0.2.0"

  context = module.context.self

  platform                 = "WEB_COMPUTE"
  enable_compute_role      = true
  compute_role_policy_arns = ["arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"]
  cache_config_type        = "AMPLIFY_MANAGED"

  github_organization = "acme"
  github_repo         = "acme-web"
  github_access_token = var.github_access_token
}
```

Naming and tagging come from [terraform-null-context](https://registry.terraform.io/modules/RaringGroup/context/null/latest). Add `_context.tf` to the calling configuration and pass `context = module.context.self`.

### Notes

- `platform` cannot be changed after the app is created. `cache_config_type` and the compute role apply to `WEB_COMPUTE` only and are ignored for `WEB`.
- The created service role gets `AdministratorAccess` by default (`iam_service_role_policy_arns`), as it always has. Narrow it, or pass `iam_service_role_arn`, for production.
- `github_access_token`, `oauth_token` and `basic_auth_password` are sensitive. The `webhook_urls` output is sensitive too, because the URL starts a build.
- `trigger_initial_build` runs `curl` on the machine that applies the configuration. Set it to `false` where `curl` is not available.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.3.0 |
| aws | >= 5.100.0 |
| null | >= 3.0.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| context | RaringGroup/context/null (Terraform Registry) | 1.0.0 |

## Resources

`aws_amplify_app`, `aws_amplify_branch`, `aws_amplify_backend_environment`, `aws_amplify_domain_association`, `aws_amplify_webhook`, `aws_iam_role`, `aws_iam_role_policy_attachment`, `null_resource` (initial build trigger). Data source: `aws_iam_policy_document`.

## Inputs

Context inputs (`namespace`, `tenant`, `project`, `environment`, `stage`, `name`, `attributes`, `tags`, `enabled`, `region`, `domain_name` and the label settings) come from terraform-null-context.

### Application

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `platform` | Platform for the Amplify app. `WEB` for static sites and single page apps, `WEB_COMPUTE` for server-side rendered apps (for example Next.js). Cannot be changed after the app is created. | `string` | `"WEB"` |
| `description` | (Optional) Description for the Amplify app. Defaults to a description naming the repository. | `string` | `null` |
| `build_spec` | (Optional) The build specification (build spec) for the Amplify app. When empty, Amplify uses the amplify.yml in the repository. | `string` | `""` |
| `custom_headers` | (Optional) YAML document of custom HTTP headers for the Amplify app (the customHttp.yml format). | `string` | `null` |
| `environment_variables` | (Optional) Environment variables for the Amplify app. | `map` | `{}` |
| `enable_branch_auto_build` | (Optional) Whether to build branches automatically when commits are pushed. | `bool` | `true` |
| `custom_rules` | (Optional) Custom rewrite and redirect rules for the Amplify app. | `list` | `[]` |
| `cache_config_type` | (Optional) CDN cache configuration for `WEB_COMPUTE` apps. Valid values: `AMPLIFY_MANAGED`, `AMPLIFY_MANAGED_NO_COOKIES`. Ignored for `WEB` apps. | `string` | `null` |

### Source repository

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `github_organization` | The GitHub organization or user where the repo lives. Not needed when `repository_url` is set. | `string` | `null` |
| `github_repo` | The name of the repo that the Amplify app is created around. Not needed when `repository_url` is set. | `string` | `null` |
| `repository_url` | (Optional) Full URL of the source repository. Overrides `github_organization` and `github_repo`. | `string` | `null` |
| `github_access_token` | (Optional) Personal access token for the source repository. It is used to create a webhook and a read-only deploy key, and is not stored. | `string` | `null` |
| `oauth_token` | (Optional) OAuth token for the source repository (Bitbucket or GitLab). Use `github_access_token` for GitHub. | `string` | `null` |

### Branches

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `branch_configuration` | (Optional) Branches to monitor and configure, keyed by branch name. | `map` | `see `_variables.tf`` |
| `enable_auto_branch_creation` | (Optional) Enables automated branch creation (and deletion) for the Amplify app. | `bool` | `false` |
| `auto_branch_creation_patterns` | (Optional) Automated branch creation glob patterns. | `list` | `["*", "*/**"]` |
| `auto_branch_stage` | (Optional) Stage for automatically created branches. Valid values: PRODUCTION, BETA, DEVELOPMENT, EXPERIMENTAL, PULL_REQUEST. | `string` | `"PULL_REQUEST"` |
| `trigger_initial_build` | (Optional) Trigger a build for each branch with `create_webhook = true` right after the webhook is created. Uses `curl` on the machine that runs Terraform. | `bool` | `true` |

### Basic authentication

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `enable_basic_auth` | (Optional) Enable basic authorization for the Amplify app. | `bool` | `false` |
| `basic_auth_username` | (Optional) Username for basic authorization. Required when basic auth is enabled on the app or any branch. | `string` | `null` |
| `basic_auth_password` | (Optional) Password for basic authorization. Required when basic auth is enabled on the app or any branch. | `string` | `null` |

### IAM

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `enable_iam_service_role` | (Optional) Create an IAM service role for the Amplify app (used by the build to deploy backend resources). | `bool` | `false` |
| `iam_service_role_arn` | (Optional) ARN of an existing IAM service role to use. Takes precedence over `enable_iam_service_role`. | `string` | `null` |
| `iam_service_role_policy_arns` | (Optional) Managed policy ARNs attached to the created service role. The default grants full access, as the module has always done; narrow it for production. | `list` | `["arn:aws:iam::aws:policy/AdministratorAccess"]` |
| `iam_permissions_boundary` | (Optional) Permissions boundary ARN for the created IAM roles. | `string` | `null` |
| `enable_compute_role` | (Optional) Create an IAM compute role for a `WEB_COMPUTE` app (the role the server-side rendering runtime assumes). | `bool` | `false` |
| `compute_role_arn` | (Optional) ARN of an existing compute role for a `WEB_COMPUTE` app. Takes precedence over `enable_compute_role`. | `string` | `null` |
| `compute_role_policy_arns` | (Optional) Managed policy ARNs attached to the created compute role. | `list` | `[]` |

### Domains

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `additional_domain_names` | (Optional) Additional domain names to associate with the Amplify app. | `set` | `[]` |
| `enable_auto_sub_domain` | (Optional) Automatically create subdomains for newly connected branches. | `bool` | `false` |
| `wait_for_domain_verification` | (Optional) Wait for the domain association to be verified before finishing. | `bool` | `false` |
| `certificate_type` | (Optional) Certificate type for the domain associations. Valid values: `AMPLIFY_MANAGED`, `CUSTOM`. When null, Amplify uses its managed certificate. | `string` | `null` |
| `custom_certificate_arn` | (Optional) ACM certificate ARN (in us-east-1) used when `certificate_type` is `CUSTOM`. | `string` | `null` |

## Outputs

| Name | Description |
|------|-------------|
| `app_id` | ID of the Amplify app. |
| `app_arn` | ARN of the Amplify app. |
| `app_name` | Name of the Amplify app. |
| `default_domain` | Default domain of the Amplify app (for example `d1234.amplifyapp.com`). |
| `platform` | Platform of the Amplify app (`WEB` or `WEB_COMPUTE`). |
| `branch_names` | Map of branch key to Amplify branch name. |
| `branch_arns` | Map of branch key to Amplify branch ARN. |
| `backend_environment_arns` | Map of branch key to backend environment ARN. |
| `webhook_urls` | Map of branch key to webhook URL. The URL is a secret: anyone with it can start a build. |
| `service_role_arn` | ARN of the IAM service role used by the app, or null. |
| `compute_role_arn` | ARN of the compute role used by a `WEB_COMPUTE` app, or null. |
| `domain_name` | Custom domain associated with the app. |
| `sub_domain` | Sub domains of the custom domain association. |
| `certificate_verification_dns_record` | DNS record that verifies the certificate of the custom domain. |
| `additional_domain_names` | Map of additional domain names. |
| `additional_sub_domains` | Map of additional domain name to sub domains. |
| `additional_certificate_verification_dns_records` | Map of additional domain name to certificate verification DNS record. |

## Examples

| Example | Scenario |
|---------|----------|
| [`complete`](examples/complete) | `WEB` app with two branches, a custom domain, basic auth on develop and single page app rewrites. Includes a `terragrunt.hcl`. |
| [`web-compute`](examples/web-compute) | `WEB_COMPUTE` (server-side rendered) app with a compute role and cache configuration. Includes a `terragrunt.hcl`. |

## Versioning

Releases follow semantic versioning and are tagged `vX.Y.Z`. Pin `?ref=` to a tag.

## Contributing

Run `make lint` before opening a pull request. Work happens on feature branches and pull requests.

## License

Apache-2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).

Derived from [cloudposse/terraform-null-label](https://github.com/cloudposse/terraform-null-label) (`_context.tf`), Copyright 2017-2020 Cloud Posse, LLC, under Apache-2.0.
