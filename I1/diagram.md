# Task I1 Diagram — Account Security Baseline (ap-south-1)

- [Root User] (MFA Enabled, 0 Access Keys, Rare Tasks Only)
  -> Console Sign-In Event -> EventBridge Rule: bootcamp-i1-root-signin-rule
  -> SNS Topic: bootcamp-i1-root-signin-alert -> Finance / Admin Email Alert

- [Named Admin IAM User: bashir] (CLI / Daily Admin in ap-south-1)
  -> IAM Access Analyzer (ACCOUNT): bootcamp-i1-external-access
  -> AWS Budget: bootcamp-i1-monthly-spend (80% threshold alert -> Finance)
