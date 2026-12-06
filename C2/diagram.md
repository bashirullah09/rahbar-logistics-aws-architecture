# Task C2 Diagram — Release Pointer & Fast Instance Startup (`ap-south-1`)

- [Release Registry / Parameter: RELEASE_VER=v1 -> v2 -> v1]
  ---> [Launch / Update Flow (No Package Download at Boot)]
  ---> [Running Instances in VPC (Tagged with Release=v1/v2)]
  ---> [Verification Query: InstanceId -> Release Tag]
