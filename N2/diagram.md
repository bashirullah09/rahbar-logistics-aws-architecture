# Task N2 Diagram — Mumbai Dev VPC (`10.10.0.0/16`, `ap-south-1`)

- VPC: bootcamp-n2-mumbai-dev (10.10.0.0/16) + IGW: bootcamp-n2-igw
  - Route Table [Public RT]: 10.10.0.0/16 -> local | 0.0.0.0/0 -> igw
  - Route Table [App RT]:    10.10.0.0/16 -> local (no IGW)
  - Route Table [DB RT]:     10.10.0.0/16 -> local (no IGW)

- AZ ap-south-1a:
  - public-1a: 10.10.0.0/24  (Public RT, MapPublicIpOnLaunch=true)
  - app-1a:    10.10.16.0/20 (App RT,    MapPublicIpOnLaunch=false)
  - db-1a:     10.10.8.0/24  (DB RT,     MapPublicIpOnLaunch=false)

- AZ ap-south-1b:
  - public-1b: 10.10.32.0/24 (Public RT, MapPublicIpOnLaunch=true)
  - app-1b:    10.10.48.0/20 (App RT,    MapPublicIpOnLaunch=false)
  - db-1b:     10.10.40.0/24 (DB RT,     MapPublicIpOnLaunch=false)

- AZ ap-south-1c:
  - public-1c: 10.10.64.0/24 (Public RT, MapPublicIpOnLaunch=true)
  - app-1c:    10.10.80.0/20 (App RT,    MapPublicIpOnLaunch=false)
  - db-1c:     10.10.72.0/24 (DB RT,     MapPublicIpOnLaunch=false)
