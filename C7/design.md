# Task C7 Design Record — Automated Rollback on Bad Releases

## Problem in My Own Words
Bad application releases can cause extended outages if rolled out all at once or left running without automated health/error rollback while keeping at least 90% serving capacity.

## Options Considered
1. **Manual rollback after user/operator reports:** Slower recovery and exposes users to prolonged errors during bad releases.
2. **Gradual canary/rolling replacement keeping >=90% capacity with automated rollback on error spike (Chosen):** Limits blast radius, preserves capacity, and rolls back automatically without human intervention; cleans up lab state in `teardown.sh`.

## What We Give Up & Trade-Offs
* **Slightly longer rollout time:** Gradual replacement and health/error observation windows add time compared to an all-at-once swap.

## Monthly Cost
* **Compute & monitoring:** Standard EC2 instance-hour and metric/alarm charges apply only while running; clean up test artifacts via `./teardown.sh` (`Project=bootcamp`, `Owner=bashir`, `Env=lab`).
