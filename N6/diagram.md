# Task N6 Diagram — Guardrails Against Accidental Public Exposure

- [Developer / Pipeline / Admin]
  --> [IAM Guardrail Policy] ---> Blocks Public DB flag, 0.0.0.0/0 on 5432, and disabling S3 Public Access Block
  --> [S3 Account BPA] -------> Enforces BlockPublicAcls / IgnorePublicAcls / BlockPublicPolicy / RestrictPublicBuckets = true
  --> [Security Group Audit] --> Flags any 0.0.0.0/0 ingress on port 5432 or unapproved ports
