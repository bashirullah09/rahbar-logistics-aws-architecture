# Task N11 Diagram — VPC Interface Endpoint (`ap-south-1`)

- [Private App Subnet (mumbai-dev: 10.10.0.0/16)]
  ---> [Endpoint SG: HTTPS 443 from 10.10.0.0/16]
  ---> [VPC Interface Endpoint: com.amazonaws.ap-south-1.ec2 (Private ENI)]
  ---> [AWS EC2 Control Plane over PrivateLink]
