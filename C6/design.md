# Task C6 Design Record — Graceful Launch and Termination

## Problem in My Own Words
New instances during scale-out could receive traffic before becoming ready, while scale-in could terminate instances before in-flight requests drain or logs reach S3.

## Options Considered
1. **Immediate instance termination and raw health checks without draining/log flush:** Fast teardown, but causes errors on in-flight requests and loses instance logs.
2. **Readiness health gating + connection draining + pre-termination log flush to S3 + clean teardown (Chosen):** Ensures instances serve only when ready and drain traffic/logs before termination, with full cleanup in `teardown.sh`.

## What We Give Up & Trade-Offs
* **Slightly longer scale-in window:** Waiting for connection draining and log flush adds a brief delay before instance termination completes.

## Monthly Cost
* **Compute & S3 storage:** Standard EC2 instance-hour and S3 storage/request charges apply only during active runs; clean up test artifacts via `./teardown.sh` (`Project=bootcamp`, `Owner=bashir`, `Env=lab`).
