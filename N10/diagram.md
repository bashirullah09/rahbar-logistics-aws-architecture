# Task N10 Diagram — Segmented TGW Route Tables (`ap-south-1`)

- [mumbai-dev: 10.10.0.0/16] ----\
                                   +--> [TGW: bootcamp-n10-tgw]
- [mumbai-staging: 10.20.0.0/16] -/      |-- rtb-isolated (dev <-> staging blocked)
                                   \    |-- rtb-shared   (propagates shared 10.40.0.0/16)
- [mumbai-shared: 10.40.0.0/16] ---/
