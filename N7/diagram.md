# Task N7 Diagram — VPC Peering (`mumbai-dev` <-> `mumbai-shared`, `ap-south-1`)

- [mumbai-dev VPC: 10.10.0.0/16]
  - app-rt ---> Route 10.40.0.0/16 ---> [VPC Peering Connection]
                                               |
- [mumbai-shared VPC: 10.40.0.0/16]            v
  - shared-rt ---> Route 10.10.0.0/16 <--------+
