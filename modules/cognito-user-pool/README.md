# cognito-user-pool

A Cognito user pool and one public app client for an application whose own
backend signs users in on their behalf: email and password, refresh, and
sign-out by revoking the refresh token. Nothing here talks to a browser or a
phone directly, so there is no hosted UI, no OAuth flow and no client secret.

What it sets, and why:

- **Lite tier** by default: the lowest per-user price, and it covers everything
  above. `user_pool_tier` raises it.
- **Email is the username**, case-insensitive, and verified by an emailed code.
- **`ALLOW_USER_PASSWORD_AUTH` and `ALLOW_REFRESH_TOKEN_AUTH` only**: no SRP,
  admin or custom flows.
- **`prevent_user_existence_errors`** on, so sign-in and password reset do not
  reveal whether an account exists.
- **Token revocation** on, 15-minute access and ID tokens, 30-day refresh token
  (all inputs).
- **`writable_attributes`** leaves out `email_verified` and
  `phone_number_verified`, so a user cannot verify their own address through
  the client.
- **Deletion protection** on: deleting a pool deletes every account in it.
- **Email** from Cognito's default sender, which is capped at 50 messages a day.
  Pass `ses_email_arn` before launch.

Not configured: MFA (off), advanced security, custom attributes, social or SAML
sign-in. Add them when an application needs them.

See [`docs/MODULE_STANDARDS.md`](../../docs/MODULE_STANDARDS.md) and
[`examples/cognito-user-pool`](../../examples/cognito-user-pool).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9, < 2.0.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.0, < 7.0.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_cognito_user_pool.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cognito_user_pool) | resource |
| [aws_cognito_user_pool_client.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cognito_user_pool_client) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_access_token_validity_minutes"></a> [access\_token\_validity\_minutes](#input\_access\_token\_validity\_minutes) | Lifetime of an access token, in minutes. Short, because a revoked refresh token cannot recall an access token that is already out. | `number` | `15` | no |
| <a name="input_deletion_protection"></a> [deletion\_protection](#input\_deletion\_protection) | Whether the pool refuses deletion (`ACTIVE`) or not (`INACTIVE`). Keep `ACTIVE` wherever real users live: deleting a pool deletes every account in it. | `string` | `"ACTIVE"` | no |
| <a name="input_id_token_validity_minutes"></a> [id\_token\_validity\_minutes](#input\_id\_token\_validity\_minutes) | Lifetime of an ID token, in minutes. | `number` | `15` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Prefix used to name every resource (e.g. "myapp-prod"). The pool is "<name\_prefix>-users" and the app client "<name\_prefix>-client". | `string` | n/a | yes |
| <a name="input_password_minimum_length"></a> [password\_minimum\_length](#input\_password\_minimum\_length) | Minimum password length. | `number` | `10` | no |
| <a name="input_refresh_token_validity_days"></a> [refresh\_token\_validity\_days](#input\_refresh\_token\_validity\_days) | Lifetime of a refresh token, in days: how long a session lasts without signing in again. | `number` | `30` | no |
| <a name="input_ses_email_arn"></a> [ses\_email\_arn](#input\_ses\_email\_arn) | ARN of a verified SES identity to send verification and reset emails from.<br/>`null` uses Cognito's default sender, which is limited to 50 emails a day and<br/>sends from a no-reply address: fine for development, not for launch. | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Common tags merged into every resource created by this module. | `map(string)` | `{}` | no |
| <a name="input_user_pool_tier"></a> [user\_pool\_tier](#input\_user\_pool\_tier) | Cognito feature plan. `LITE` covers email and password sign-in, refresh and<br/>token revocation at the lowest per-user price; `ESSENTIALS` and `PLUS`<br/>cost more per monthly active user and add features this module does not<br/>configure. | `string` | `"LITE"` | no |
| <a name="input_writable_attributes"></a> [writable\_attributes](#input\_writable\_attributes) | Attributes a user may set through the app client. Leaves out `email_verified`,<br/>`phone_number_verified`, `sub` and `updated_at`, so a caller cannot mark their<br/>own address verified even if the application forgets to forbid it. | `list(string)` | <pre>[<br/>  "email",<br/>  "name",<br/>  "given_name",<br/>  "family_name",<br/>  "middle_name",<br/>  "nickname",<br/>  "preferred_username",<br/>  "picture",<br/>  "profile",<br/>  "website",<br/>  "gender",<br/>  "birthdate",<br/>  "zoneinfo",<br/>  "locale",<br/>  "phone_number",<br/>  "address"<br/>]</pre> | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_client_id"></a> [client\_id](#output\_client\_id) | ID of the public app client the application signs users in with. |
| <a name="output_issuer"></a> [issuer](#output\_issuer) | The `iss` claim of the pool's tokens. Its `/.well-known/jwks.json` holds the keys that verify them. |
| <a name="output_user_pool_arn"></a> [user\_pool\_arn](#output\_user\_pool\_arn) | ARN of the user pool. |
| <a name="output_user_pool_id"></a> [user\_pool\_id](#output\_user\_pool\_id) | ID of the user pool (e.g. `us-east-2_AbCdEfGhI`). |
<!-- END_TF_DOCS -->
