# Task C5 Design Record — Traffic & Nightly Job Scaling Strategy

## Problem in My Own Words
Rahbar Logistics sees ~15,000 daily tracking lookups (9:00–21:00 PKT), 5x evening/sale spikes announced a week ahead, and a 3-hour restartable nightly reconciliation job, needing <500 ms p95 latency and low overnight cost.

## Options Considered
1. **Static over-provisioned capacity 24/7:** Simple to operate, but wastes money during off-peak and overnight hours.
2. **Scheduled scaling for known peaks/campaigns + dynamic/target scaling for traffic + fault-tolerant/restartable nightly job capacity with clean teardown (Chosen):** Aligns capacity with predictable daily curves, pre-announced campaigns, and checkpointed batch execution while keeping overnight spend low.

## What We Give Up & Trade-Offs
* **Coordination between scheduled and dynamic scaling:** Scheduled actions and target/metric policies can overlap if thresholds are not aligned, and reclaimed batch capacity requires checkpoint/restart handling.

## Monthly Cost
* **Compute & scaling:** Billed per instance-hour while running in `ap-south-1`; clean up test resources via `./teardown.sh` (`Project=bootcamp`, `Owner=bashir`, `Env=lab`).
