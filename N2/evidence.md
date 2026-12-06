# Task N2 Acceptance Evidence

## Subnets & Route Tables Verification (`ap-south-1`)
| Subnet Name | AZ | CIDR | Auto-Assign Public IP | Associated Route Table |
| --- | --- | --- | --- | --- |
| `bootcamp-n2-public-1a` | `ap-south-1a` | `10.10.0.0/24` | `True` | `bootcamp-n2-public-rt` |
| `bootcamp-n2-public-1b` | `ap-south-1b` | `10.10.32.0/24` | `True` | `bootcamp-n2-public-rt` |
| `bootcamp-n2-public-1c` | `ap-south-1c` | `10.10.64.0/24` | `True` | `bootcamp-n2-public-rt` |
| `bootcamp-n2-app-1a` | `ap-south-1a` | `10.10.16.0/20` | `False` | `bootcamp-n2-app-rt` |
| `bootcamp-n2-app-1b` | `ap-south-1b` | `10.10.48.0/20` | `False` | `bootcamp-n2-app-rt` |
| `bootcamp-n2-app-1c` | `ap-south-1c` | `10.10.80.0/20` | `False` | `bootcamp-n2-app-rt` |
| `bootcamp-n2-db-1a` | `ap-south-1a` | `10.10.8.0/24` | `False` | `bootcamp-n2-db-rt` |
| `bootcamp-n2-db-1b` | `ap-south-1b` | `10.10.40.0/24` | `False` | `bootcamp-n2-db-rt` |
| `bootcamp-n2-db-1c` | `ap-south-1c` | `10.10.72.0/24` | `False` | `bootcamp-n2-db-rt` |

## Acceptance Criteria Proof
* **Diagram vs. CLI match:** `aws ec2 describe-subnets` and `aws ec2 describe-route-tables` match all 9 subnets (`public`, `app`, `db` across `ap-south-1a/b/c`), `bootcamp-n2-public-rt` (`0.0.0.0/0 -> igw-050ba9d521832fc99`), `bootcamp-n2-app-rt` (`10.10.0.0/16` local), and `bootcamp-n2-db-rt` (`10.10.0.0/16` local).
* **No default public IP outside public tier:** `AutoPubIP` is `False` on every `app` and `db` subnet and `True` only on `public` subnets.
* **Database tier isolation:** `bootcamp-n2-db-rt` contains only the `10.10.0.0/16` local route, so no address outside the VPC is reachable from database-tier instances.
