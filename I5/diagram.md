# Task I5 Diagram — Squad Self-Service via ABAC (ap-south-1)

- [Single Shared Developer Policy: bootcamp-i5-squad-self-service]
  - Condition: aws:PrincipalTag/Squad == aws:ResourceTag/Squad
  - Actions: ec2:StartInstances, ec2:StopInstances, ec2:TerminateInstances (scoped to ap-south-1 instances)
  - Guard: Deny tagging/re-tagging attempts that try to change Squad ownership

- [Tracking Squad Users (Tag: Squad=Tracking)] -> Allowed only on EC2 instances tagged Squad=Tracking
- [Pickups Squad Users (Tag: Squad=Pickups)]   -> Allowed only on EC2 instances tagged Squad=Pickups
