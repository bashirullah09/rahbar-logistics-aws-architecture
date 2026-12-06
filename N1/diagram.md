# Task N1 Diagram — Five-Year Non-Overlapping CIDR Plan

- Existing / External Networks (Reserved / Non-Overlapping):
  - Office LAN: 192.168.0.0/16
  - Partner Warehouse VPC: 10.100.0.0/16

- Mumbai (ap-south-1):
  - mumbai-dev:      10.10.0.0/16 (3 AZs x [Public /24, App /20, DB /24])
  - mumbai-staging:  10.20.0.0/16 (3 AZs x [Public /24, App /20, DB /24])
  - mumbai-prod:     10.30.0.0/16 (3 AZs x [Public /24, App /20, DB /24])
  - mumbai-shared:   10.40.0.0/16 (3 AZs x [Public /24, App /20, DB /24])

- Singapore (ap-southeast-1):
  - singapore-dev:     10.50.0.0/16 (3 AZs x [Public /24, App /20, DB /24])
  - singapore-staging: 10.60.0.0/16 (3 AZs x [Public /24, App /20, DB /24])
  - singapore-prod:    10.70.0.0/16 (3 AZs x [Public /24, App /20, DB /24])
  - singapore-shared:  10.75.0.0/16 (3 AZs x [Public /24, App /20, DB /24])
