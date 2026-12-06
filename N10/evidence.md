# Task N10 Acceptance Evidence

## Segmented Transit Gateway Route Tables & Route Verification (`ap-south-1`)
* **Build Output:** `CREATED TGW_ID=tgw-0f9e7aaa42cfe628d RTB_SPOKE_ID=tgw-rtb-0f861c7ad2a7b6e20 RTB_SHARED_ID=tgw-rtb-0b2a2441a7fc47f00`
* **Verification:** Inspected active routes on `tgw-rtb-0f861c7ad2a7b6e20` (`bootcamp-n10-rtb-spokes`) and `tgw-rtb-0b2a2441a7fc47f00` (`bootcamp-n10-rtb-shared`) via `aws ec2 search-transit-gateway-routes`, confirming spoke isolation (`dev` and `staging` associated with the spoke table; `shared` propagated into the spoke table while `dev` and `staging` propagate into the shared table).

## Cleanup Proof
* **Command:** `./teardown.sh | cat`
  * **Output:** `TEARDOWN TASK N10 COMPLETE`
  * **Proof:** Deleted non-default Transit Gateway route tables, detached/deleted spoke VPC attachments, deleted the Transit Gateway, and removed temporary spoke VPCs (`bootcamp-n10-mumbai-staging` and `bootcamp-n10-mumbai-shared`).
