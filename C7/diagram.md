# Task C7 Diagram — Gradual Release & Automatic Rollback

- [Release v2 Gradual Rollout (>=90% Capacity Retained)]
  ---> [Error Rate / Health Check Evaluated]
        |-- Healthy   ---> [Complete Rollout to v2]
        |-- Degraded  ---> [Automatic Rollback to v1]
