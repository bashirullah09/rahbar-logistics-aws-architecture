# Task I5 Design Record — Team Self-Service Without a Policy per Person

## Problem in My Own Words
Four developers split across two squads (`Tracking` and `Pickups`) need self-service control (`start`, `stop`, `terminate`) over their own squad's EC2 instances while being blocked from touching or taking over the other squad's instances. New developers join regularly and squad assignments shift, so we must use one shared policy across all developers without per-person policies or policy edits on roster changes.

## Options Considered
1. **Separate IAM policy per developer or per squad:** Works initially, but requires editing or creating policies whenever a developer joins or moves between squads, increasing drift and error risk.
2. **Attribute-Based Access Control (ABAC) using `Squad` tags on both IAM users/principals and EC2 resources with one shared policy (Chosen):** Grants `ec2:StartInstances`, `ec2:StopInstances`, and `ec2:TerminateInstances` only when `aws:ResourceTag/Squad` matches `aws:PrincipalTag/Squad`, and restricts `ec2:CreateTags`/`ec2:DeleteTags` so developers cannot re-tag or hijack another squad's instance.

## What We Give Up & Trade-Offs
* **Tag discipline requirement:** ABAC depends on consistent `Squad` tagging on both developers and instances; untagged or mis-tagged instances are safely denied until properly tagged, and developers give up unrestricted tag edits on arbitrary resources.

## Monthly Cost
* **~$0.00 / month** for IAM policies, tags, and policy simulations; running/terminating any test EC2 instances is billed per-second/per-hour while active and should be torn down immediately after testing (`Project=bootcamp`, `Owner=bashir`, `Env=lab`).
