# Task C1 Diagram — Default Launch Protections (`ap-south-1`)

- [New EC2 Launch Request]
  |-- HttpTokens=optional (insecure) ---> [Rejected by EC2 API]
  |-- HttpTokens=required + Tags ---> [EC2 Instance Created]
        |-- EBS Volume ---> [Encrypted by Default (ap-south-1)]
        |-- IMDSv1 (no token) ---> [401 Unauthorized / Rejected]
