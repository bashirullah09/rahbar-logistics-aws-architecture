# Task C5 Diagram — Scaling Strategy for Rahbar Logistics (`ap-south-1`)

- [Daily Traffic + 5x Evening Rush + Announced Campaigns]
  ---> [Scheduled + Dynamic Capacity Policy]
  ---> [Web / API Tier (<500ms p95 Target)]

- [3-Hour Nightly Reconciliation Job (Checkpointed/Restartable)]
  ---> [Low-Cost / Interruptible Batch Capacity -> Auto-Resume from Checkpoint]
