# Automated Tests

Add realistic tests after each Terraform stack has resources and well-defined expected behaviour.

Candidate checks include policy assignments at intended scopes, network-access settings, diagnostic destinations and expected Terraform outputs. Use read-only or scoped test operations where possible. Keep negative deployment tests confined to disposable owned lab resources.

Static formatting and configuration validation already run in the GitHub Actions workflow. They are not substitutes for live security control tests.
