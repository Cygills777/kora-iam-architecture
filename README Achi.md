# Kora Group IAM architecture

Architecture diagram for the Kora Group identity and access portfolio project. Kora Group is a fictional company with three business units, Kora Pay, Kora Insure and Kora Retail, each in its own AWS account under one AWS Organization.

![Kora Group IAM architecture](docs/architecture.png)

Draft v0.1. Pink numbers match the eight workstreams below. Dashed outlines are assumptions still to be confirmed. A scalable version is in [docs/architecture.svg](docs/architecture.svg).

## How it fits together

People and their groups live in Microsoft Entra ID. AWS IAM Identity Center trusts Entra for sign-in (SAML) and receives users and groups from it (SCIM), then turns permission sets into short-lived SSO roles in each business-unit account. SCPs from the management account cap what any role can do. A security and audit account collects CloudTrail, alerts on break-glass use and exports quarterly access reports.

## Workstreams

| # | Workstream | Where it sits |
|---|---|---|
| 1 | Identity provider + SSO | Entra users, groups and enterprise app; IAM Identity Center; SSO roles in each account |
| 2 | MFA / Conditional Access | Conditional Access, fed by Intune device compliance, gating sign-in to the AWS app |
| 3 | Joiner / mover / leaver automation | Entra group changes flow over SCIM to Identity Center; CloudTrail records every change |
| 4 | Short-lived credentials | No IAM users or access keys; SCP denies `iam:CreateAccessKey`; IAM Roles Anywhere for workloads outside AWS |
| 5 | Guardrails vs day-to-day access | SCPs edited only by platform-admins; engineer-built roles must carry a permission boundary |
| 6 | Non-human identities | Service roles, Secrets Manager rotation, inventory of machine credentials |
| 7 | Break-glass access | Two emergency users; CloudTrail to EventBridge to SNS alert on any use; time-boxed with a review checklist |
| 8 | Privileged access recertification | Quarterly Lambda exports who has admin where to an S3 report for sign-off |

## Assumptions in this draft

- A separate security and audit account holds CloudTrail, alerting and reports.
- Break-glass users are IAM users in the management account. SCPs never apply to the management account, so the access-key deny does not cover them.
- Joiner, mover and leaver changes are made directly in Entra, with no HR system feeding them.
- Roles Anywhere certificates come from a self-made CA.
