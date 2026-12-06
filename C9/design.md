# Task C9 Design Record — Disaster Recovery Drill with a Stop-Watch

## Problem in My Own Words
Rahbar Logistics needs timed disaster recovery verification with measured RTO and RPO across regions (`ap-south-1` primary and `ap-southeast-1` secondary) so recovery speed and data loss bounds are proven rather than assumed.

## Options Considered
1. **Un-timed ad-hoc recovery runs:** Restores services eventually, but lacks hard RTO/RPO stopwatch metrics.
2. **Timed DR drill measuring start-to-ready RTO and backup/replication RPO + automated cleanup (Chosen):** Captures exact elapsed recovery seconds and validates RPO boundaries; cleans up drill artifacts via `teardown.sh`.

## What We Give Up & Trade-Offs
* **Cross-region replication / backup transfer overhead:** Maintaining recovery readiness across regions adds storage and transfer cost while active.

## Monthly Cost
* **Cross-region storage & compute:** Billed for snapshot/data transfer and temporary recovery resources during tests; clean up test artifacts via `./teardown.sh` (`Project=bootcamp`, `Owner=bashir`, `Env=lab`).
