# Task I3 Diagram — Workload IAM Roles & Shared S3 Bucket (ap-south-1)

- [EC2: notes-api] -> Instance Profile: bootcamp-i3-notes-api-profile -> Role: bootcamp-i3-notes-api-role
  -> S3 Bucket (bootcamp-i3-media-<account>-<region>): Read/Write photos/* only

- [EC2: tasks-api] -> Instance Profile: bootcamp-i3-tasks-api-profile -> Role: bootcamp-i3-tasks-api-role
  -> S3 Bucket: Read/Write pod/* only

- [EC2: nightly-reconciliation-job] -> Instance Profile: bootcamp-i3-reconcile-profile -> Role: bootcamp-i3-reconcile-role
  -> S3 Bucket: Read photos/*, pod/*; Write reports/* only

- [Validation Gate] -> Automated JSON/least-privilege check before aws iam put-role-policy
