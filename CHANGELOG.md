## 0.11.2 (2026-12-19)


- fix(neon-postgres): default suspend_timeout_seconds to null (#42)
- A Free organization refuses any explicit suspend interval (HTTP 412).
- Co-authored-by: Claude Sonnet 5.5 <noreply@anthropic.com>

## 0.11.1 (2026-12-18)


- fix(neon-postgres): require both secret ids so the plan can be computed (#41)
- count on the connection URI resources depended on secrets created in the same
apply, so terraform plan failed with Invalid count argument.
- Co-authored-by: Claude Sonnet 5.5 <noreply@anthropic.com>

## 0.11.0 (2026-12-18)


- feat(neon-postgres): add a Neon Postgres project module (#40)
- Creates the project, application database, an owner role for migrations and a
least-privilege app role. Connection URLs are written to Secrets Manager with a
write-only argument, so they never reach state.
- Co-authored-by: Claude Sonnet 5.5 <noreply@anthropic.com>

## 0.10.0 (2026-12-14)


- feat(cognito-user-pool): add a Cognito user pool and public app client module (#39)
- A Lite-tier pool with email as the username and one public app client for an
application whose own backend signs users in: password sign-in and refresh
only, token revocation on, short access and ID tokens, a writable-attribute
allowlist that leaves out the verified flags, and deletion protection on.
- Co-authored-by: Claude Sonnet 5.5 <noreply@anthropic.com>

## 0.9.2 (2026-12-11)


- chore(deps): update minor-updates (#38)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>

## 0.9.1 (2026-12-10)


- chore(deps): update dependency terraform to v1.17.3 (#37)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>

## 0.9.0 (2026-12-09)


- feat: add container-lambda and http-api modules, and a second-region certificate (#36)
- container-lambda is the ECR repository and Lambda function for any HTTP
service. http-api puts an API Gateway HTTP API on a custom domain in front
of it. route53-acm gains create_validation_records so a second instance can
issue a certificate in another region.
- Co-authored-by: Claude Sonnet 5.5 <noreply@anthropic.com>

## 0.8.8 (2026-12-09)


- chore(deps): update dependency checkov to v3.4.14 (#35)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>

## 0.8.7 (2026-12-08)


- chore(deps): update dependency checkov to v3.4.12 (#34)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>

## 0.8.6 (2026-12-06)


- chore(deps): update minor-updates (#33)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>

## 0.8.5 (2026-11-20)


- chore(deps): update minor-updates (#32)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>

## 0.8.4 (2026-11-19)


- chore(deps): update minor-updates (#31)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>

## 0.8.3 (2026-11-16)


- chore(deps): update terraform aws to v6.72.0 (#29)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>
Co-authored-by: Daniel Long <24.daniel.long@gmail.com>

## 0.8.2 (2026-11-16)


- fix: hide terraform-docs providers section (#30)
- * fix: hide terraform-docs providers section so lockfile bumps don't break docs check
- The root .terraform-docs.yml was never picked up because the hook runs
per module directory. Pass it explicitly and regenerate READMEs.
- Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
- * fix: terraform docs config
- ---------
- Co-authored-by: Claude Sonnet 5.5 <noreply@anthropic.com>

## 0.8.1 (2026-11-10)


- chore(deps): update terraform aws to v6.58.0 (#17)
- * chore(deps): update minor-updates
- * chore: update docs
- ---------
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>
Co-authored-by: Daniel Long <24.daniel.long@gmail.com>

## 0.8.0 (2026-10-09)


- feat: add nextjs-cloudfront module and single-apply CloudFront wiring (#28)
- Add the nextjs-cloudfront module: a CloudFront distribution in front of
the nextjs-lambda Function URL through Lambda origin access control,
with an optional S3 origin for /_next/static/*, an apex-to-www redirect
CloudFront Function, baseline security headers, and TLS 1.2 minimum.
- Add allow_cloudfront_invoke to nextjs-lambda so its CloudFront
permissions are gated on a plan-time bool instead of the distribution
ARN. That lets one root create the distribution and its permissions in
a single apply.
- Co-authored-by: Cursor <cursoragent@cursor.com>

## 0.7.2 (2026-10-08)


- chore: migrate to github-actions-library v7 (#27)
- Co-authored-by: Cursor <cursoragent@cursor.com>

## 0.7.1 (2026-10-06)


- chore: migrate to github-actions-library v6 (#26)
- Co-authored-by: Cursor <cursoragent@cursor.com>

## 0.7.0 (2026-10-02)


- feat: add nextjs-lambda module (#25)
- Co-authored-by: Cursor <cursoragent@cursor.com>

## 0.6.0 (2026-09-10)


- feat: add route53-acm module for zone adopt and us-east-1 ACM (#24)
- DNS-validated apex+wildcard cert with data-only Route 53 lookup, intended
for per-app shared infra callers via providers = { aws = aws.us_east_1 }.
- Co-authored-by: Cursor <cursoragent@cursor.com>

## 0.5.0 (2026-08-31)


- ci: update merge to use github app token (#23)
- feat: add nextjs-assets module (#22)
- * feat: add nextjs-assets module
- Private S3 bucket for Next.js static assets with deferred CloudFront OAC
policy, so consumers can deploy before a distribution exists.
- Co-authored-by: Cursor <cursoragent@cursor.com>
- * fix: commit multi-platform provider lock hashes
- terraform init only records the host platform; CI on linux_amd64 was
rewriting the lock file and failing terraform_validate with "files were
modified". Document and add make providers-lock for future modules.
- Co-authored-by: Cursor <cursoragent@cursor.com>
- ---------
- Co-authored-by: Cursor <cursoragent@cursor.com>
- chore(deps): update 24dlong/github-actions-library action to v5 (#21)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>

## 0.4.0 (2026-08-21)


- feat: support github environments for OIDC (#19)

## 0.3.7 (2026-08-21)


- fix: remove extra setup-lint command (#20)

## 0.3.6 (2026-08-21)


- chore(deps): update 24dlong/github-actions-library action to v4 (#18)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>

## 0.3.5 (2026-08-10)


- chore(deps): update dependency checkov to v3.3.9 (#16)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>

## 0.3.4 (2026-08-06)


- fix: fix non-deterministic terraform docs run (#13)

## 0.3.3 (2026-08-06)


- chore(deps): update minor-updates (#14)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>

## 0.3.2 (2026-08-05)


- chore(deps): update minor-updates (#10)
- * chore(deps): update minor-updates
- * ci: explicitly set top-level permissions
- * fix: pin python version
- ---------
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>
Co-authored-by: Daniel Long <24.daniel.long@gmail.com>

## 0.3.1 (2026-08-04)


- chore(deps): update terraform aws to v6 (#12)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>

## 0.3.0 (2026-07-31)


- feat(github-oidc): add GitHub Actions OIDC provider and deploy role module (#9)
- Adds a reusable module creating the token.actions.githubusercontent.com
OIDC provider plus a least-privilege IAM role scoped to a single GitHub
repository (and optionally branch) via the sub claim. Supports reusing an
existing OIDC provider (create_oidc_provider = false) since AWS accounts
allow only one provider per URL. Grants no permissions itself; callers
attach their own via managed_policy_arns / inline_policy_json.
- Includes a runnable example, README updates marking the module implemented,
and a new MODULE_STANDARDS.md section documenting the account-level-
singleton input pattern for future modules.

## 0.2.1 (2026-07-31)


- chore(deps): update pre-commit hook pre-commit/pre-commit-hooks to v6 (#11)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>
- ci: manages tooling versions using mise (#8)

## 0.2.0 (2026-07-30)


- feat(terraform-state): add Terraform remote state module (#4)
- * feat(terraform-state): add Terraform remote state module
- Add the terraform-state module: a private, encrypted, versioned S3
bucket for Terraform remote state with S3 native locking support (no
DynamoDB table required). Includes public access block, TLS-only
bucket policy, optional KMS encryption, optional access logging,
lifecycle rules (noncurrent-version expiration and incomplete
multipart upload abort), a runnable example, terraform-docs generated
README, and a repository-level Checkov config skipping two checks
(event notifications, cross-region replication) that don't apply to
this repository's internal building-block modules. Point the
terraform_checkov pre-commit hook at that config via the
__GIT_WORKING_DIR__ placeholder, and stop tracking generated
.terraform.lock.hcl files for modules/examples.
- Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>
- * fix(docs): exclude examples directory from terraform-docs generation
- Add an exclude regex to the terraform_docs pre-commit hook so example
directories no longer get an auto-generated README.md. Remove the
generated examples/terraform-state/README.md and document the
exclusion in docs/MODULE_STANDARDS.md.
- Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>
- * bump: bump terraform docs version
- ---------
- Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>
- ci: install terraform docs in pull_request workflow (#7)

## 0.1.1 (2026-07-30)


- chore(deps): update actions/setup-python action to v7 (#5)
- Co-authored-by: 24dlong-renovate[bot] <286791535+24dlong-renovate[bot]@users.noreply.github.com>

## 0.1.0 (2026-07-29)


- feat: scaffold repository
- Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>
