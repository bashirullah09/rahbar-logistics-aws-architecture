# Task I2 Design Record — An Access Model for the People

## Problem in My Own Words
Rahbar Logistics needs a structured IAM access model for its people and roles (CTO, 4 developers, 1 DevOps contractor, finance manager, 2 external auditors, and a SaaS monitoring vendor). No permissions may be attached directly to individual users, nothing may work without MFA, auditors must see configurations without reading customer data, the finance manager must see only billing/budgets, and developers may modify dev/staging while remaining read-only on `Env=prod`.

## Options Considered
1. **Individual user policies without MFA enforcement:** Simple to set up for a small team, but violates least privilege, does not scale past a handful of people, and leaves accounts vulnerable without MFA.
2. **Group-based IAM access + explicit MFA condition + role/policy separation for auditors, finance, and developers (Chosen):** Organizes staff into functional IAM groups/policies with explicit `aws:MultiFactorAuthAge` (MFA) enforcement, restricts auditors from `s3:GetObject`, scopes finance to billing/budgets (`ce:*`, `budgets:*`, `account:*`), and explicitly denies mutating/stopping/terminating actions on resources tagged `Env=prod` for developers.

## What We Give Up & Trade-Offs
* **Identity organization & scaling to 100 staff:** Grouping permissions by job function (Developers, DevOps, Finance, Auditors, CTO) rather than per-person policies scales cleanly to 100+ staff because onboarding or offboarding a person only changes group membership. What we give up is custom one-off exceptions per employee, which keeps policy maintenance predictable.
* **Multi-account SSO & company directory:** Once Rahbar grows to multiple accounts and an enterprise directory (such as Okta/Azure AD/Google Workspace), **AWS IAM Identity Center** with SAML/SCIM federation is the right sign-in architecture. We cannot build the full multi-account Organization + IAM Identity Center setup inside a standalone Free/sandbox account because joining an AWS Organization moves a Free plan account to a Paid plan and expires Free Tier credits immediately, and multi-account OU/SCP governance requires an Organization.

## Monthly Cost
* **~$0.00 / month** (IAM users, groups, policies, and policy simulation/testing incur no extra charge).
