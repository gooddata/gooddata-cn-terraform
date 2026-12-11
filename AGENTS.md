# AGENTS.md

Terraform for deploying GoodData.CN on AWS, Azure, STACKIT, and local (k3d) environments.

Root modules: `aws/`, `azure/`, `stackit/`, `local/`. Shared modules: `modules/`.

## Terraform workflow

- After you edit `.tf` or `.tfvars` files:
  1. Run `terraform fmt -recursive` from the repo root until it produces no diff.
  2. In each affected root module, run `terraform init -backend=false`, then `terraform validate`.
  3. Fix any errors. If you cannot fix one, report it.
- When a change touches a shared module, plan each root module (`aws/`, `azure/`, `stackit/`, `local/`):
  1. Copy `settings.tfvars.example` to `settings.tfvars` (git ignores it) and set the values.
  2. Run `terraform init`, then `terraform plan -var-file=settings.tfvars`.
  3. Errors from missing state or credentials are expected when no cluster exists. Look only for configuration errors: missing variables, type mismatches, invalid references.

## Commit messages

Use [Conventional Commits](https://www.conventionalcommits.org/): `<type>(<scope>): <description>`, for example `feat(observability): add Grafana Dex SSO`.

- Types: `feat`, `fix`, `docs`, `chore`, `refactor`, `perf`, `test`, `build`, `ci`.
- Mark breaking changes with `!` after the type or scope, or add a `BREAKING CHANGE:` footer.
- Keep the description short and lowercase. Add a body when more context helps.
