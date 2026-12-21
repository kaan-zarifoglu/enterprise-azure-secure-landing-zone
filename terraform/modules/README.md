# Reusable Terraform Modules

Add modules when implementation and genuine reuse justify the abstraction.

Candidate building blocks:

- Management groups and subscription associations
- Policy initiative and scoped assignments
- Hub/spoke networking and peering
- Private endpoint and DNS
- Monitoring and diagnostic settings
- Workload identity and role assignments

Evaluate suitable Azure Verified Modules before writing custom modules. Each implemented module should document inputs, outputs, security assumptions and provider constraints. Avoid duplicate resource ownership between stacks.
