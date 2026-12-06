# Task C1 Design Record — Default Launch Standards (ap-south-1)

## Problem in My Own Words
New EC2 instances in `ap-south-1` could be launched with unencrypted EBS volumes, IMDSv1 allowed without a session token, or missing ownership tags.

## Options Considered
1. **Rely on developers/console users to remember IMDSv2, encryption, and tags:** Easy to miss and leaves account-wide gaps.
2. **Enable account-region EBS encryption by default + enforce IMDSv2 (`HttpTokens=required`) at launch + tag/verify instances (Chosen):** Enforces encryption on all new EBS volumes in `ap-south-1` and rejects launches that explicitly disable IMDSv2 tokens; tears down cleanly via `teardown.sh`.

## What We Give Up & Trade-Offs
* **Legacy IMDSv1 clients:** Any legacy tool that does not fetch an IMDSv2 session token will be rejected, which is desired for security.

## Monthly Cost
* **EBS encryption by default:** `$0.00` extra (standard `gp3` / instance charges apply while running; clean up test instances via `./teardown.sh`; tags: `Project=bootcamp`, `Owner=bashir`, `Env=lab`).
