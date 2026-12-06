# Task I1 Design Record — Secure the Account Before Anyone Joins

## Problem in My Own Words
Rahbar Logistics opened a new AWS account where the CTO signed in as `root` with a personal email address. Before adding staff, contractors, vendors, or workloads, we must lock down the root user, shift daily administration to a named non-root identity, alert on any root sign-in, enforce sound password hygiene, detect externally shared resources, and notify the finance manager on monthly spend.

## Options Considered
1. **Keep daily admin on Root with email alerts only:** Fast initially, but leaves full unrestricted account power active daily and increases blast radius if credentials are exposed.
2. **Use IAM user/role with MFA for daily admin + EventBridge/SNS root alert + IAM Access Analyzer + AWS Budgets (Chosen):** Separates routine administration from root, provides real-time root sign-in alerts, continuously flags externally shared resources in `ap-south-1`, and notifies the finance manager on monthly spend at near-zero cost ($0/month within free/budget tiers).

## What We Give Up & Trade-Offs
* **Root custody & recovery:** Root email, strong password, and hardware/authenticator MFA are stored in a restricted password vault/safe owned by the CTO with a documented succession/recovery runbook (including alternate contact/verification steps if the CTO leaves). Giving up convenience means an extra vault/MFA step for rare tasks (such as account closure or certain account-level billing/root-only actions).
* **Password rotation:** Minimum 14-character complexity policy **without** forced periodic rotation. Modern guidance (AWS/NIST) shows forced periodic rotation often pushes users toward predictable password increments (`Pass1`, `Pass2`) and written-down notes; strong unique passwords + MFA + breach checks give better security with lower operational friction.
* **External reachability detection:** Account-level IAM Access Analyzer detects externally shared resources/policies, though network exposure still requires VPC security group, NACL, and public-IP/exposure checks in Track 2.

## Monthly Cost
* **~$0.00 / month** (IAM policies, IAM Access Analyzer account analyzer, EventBridge rule, SNS email notifications within free allowance, and 1 AWS Cost Budget under free/low-cost usage).
