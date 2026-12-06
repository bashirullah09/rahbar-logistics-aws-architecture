# Task N5 Diagram — Zero-Open-Port Admin & DB Debugging Access (`ap-south-1`)

- [Named Engineer / Developer IAM Identity] -> AWS CLI / SSM Session Manager (NO port 22 or 5432 open to 0.0.0.0/0)
  -> [Private App Instance (app-1a/1b/1c)] -> Interactive Shell (logged to CloudTrail / SSM logs by named user)
  -> [Private PostgreSQL (db-1a/1b/1c:5432)] -> Scoped port-forwarded debug session from authorized developer
