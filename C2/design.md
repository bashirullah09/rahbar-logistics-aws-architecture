# Task C2 Design Record — Fast Boot & Versioned Release Rollout (ap-south-1)

## Problem in My Own Words
Downloading packages and application bundles during EC2 boot makes startup slow, introduces mirror failure risk, and makes weekly releases and rollbacks inconsistent across instances.

## Options Considered
1. **Install OS packages and pull app artifacts on every EC2 boot:** Slower boot-to-ready time and fragile when an external mirror or registry is slow or down.
2. **Pre-configured/immutable image baseline with centralized release pointer (`RELEASE_VER`) & one-step rollback (Chosen):** Instances boot without package downloads at startup, release updates (`v1` -> `v2`) and rollbacks (`v2` -> `v1`) happen in one place, and running instances report their release version; `teardown.sh` cleans up test instances.

## What We Give Up & Trade-Offs
* **Image rebuild overhead:** Baking new OS/runtime patches requires updating the base image/template periodically rather than installing everything dynamically on boot.

## Monthly Cost
* **Compute & storage:** Standard `t3.micro` / `gp3` charges apply only while test instances run; clean up immediately via `./teardown.sh` (`Project=bootcamp`, `Owner=bashir`, `Env=lab`).
