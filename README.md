# terraform-aws-amplify-app

Terraform module that creates an AWS Amplify app with branches, a custom domain, an optional IAM service role and webhooks.

Part of the [Raring Group](https://github.com/raringgroup) Terraform module library.

## Usage

```hcl
module "amplify" {
  source = "git::https://github.com/raringgroup/terraform-aws-amplify-app.git?ref=v0.1.0"

  context = module.context.self

  github_organization = "<github-organization>"
  github_repo         = "<github-repository>"
  # See examples/hello-world for the complete set of inputs.
}
```

Naming and tagging come from [`terraform-null-context`](https://github.com/raringgroup/terraform-null-context). Add `_context.tf` to the calling configuration and pass `context = module.context.self`. The context inputs (`enabled`, `namespace`, `environment`, `label_order`, ...) can also be set directly on the module block; they override the passed context.

## Requirements

| Name | Version |
|------|---------|
| terraform | `>= 1.0` |
| random | `>= 2.2` |

## Examples

Each example is self-contained and calls the module with `source = "../../"`.

| Example | Scenario |
|---------|----------|
| [`hello-world`](examples/hello-world) | Amplify app with a custom domain, SSL certificate and S3 site. |
| [`jekyll`](examples/jekyll) | Amplify app that builds a Jekyll site from a GitHub repository. |

## Inputs and outputs

See the variable and output files in this repository for all inputs and outputs.

## Versioning

Releases follow semantic versioning and are tagged `vX.Y.Z`. Pin `?ref=` to a tag.

## Contributing

Work happens on `develop` through feature branches and pull requests. See the Raring Group gitflow standards.

## License

Apache-2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).

Derived from [cloudposse/terraform-null-label](https://github.com/cloudposse/terraform-null-label) (`_context.tf`), Copyright 2017-2020 Cloud Posse, LLC, under Apache-2.0.
