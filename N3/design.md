# Task N3 Design Record — Internet Egress for Private Servers

## Problem in My Own Words
App servers in private subnets (`10.10.16.0/20`, `10.10.48.0/20`, `10.10.80.0/20`) need outbound internet access for OS updates, AWS APIs, and calling Rahbar Logistics' SMS provider, which requires pre-registered static source IP addresses. Database subnets must remain completely isolated from the internet, outbound IPs must stay unchanged when app instances are replaced, single-AZ loss should be handled cleanly, and monthly spend must stay minimal.

## Egress Options Compared
1. **Single-AZ NAT Gateway in `public-1a` with Elastic IP (Chosen for cost-conscious lab/dev):** Uses one Elastic IP + NAT Gateway in `ap-south-1a` for `app-rt` (`0.0.0.0/0 -> nat-gw`). Gives a fixed Elastic IP for the SMS allowlist across app instance replacements and low baseline cost, while failing over to `ap-south-1b/1c` capacity if `ap-south-1a` fails (though if `ap-south-1a` itself goes down, egress through a single-AZ NAT gateway in `1a` is disrupted until moved/multi-AZ).
2. **Multi-AZ NAT Gateways (one per AZ: `1a`, `1b`, `1c`):** Highest AZ fault tolerance for outbound NAT (each AZ has its own NAT Gateway + Elastic IP), with zero cross-AZ NAT data processing overhead when staying in-AZ, but triples hourly NAT + EIP fixed costs and adds 3 static IPs to register with the SMS provider.
3. **NAT Gateway availability mode options (single-AZ vs. regional/multi-AZ NAT gateway deployment models):** Regional/multi-AZ NAT gateway deployments avoid single-AZ NAT failure points across AZs at higher monthly cost compared to a single-AZ NAT gateway, while still keeping `db-rt` disconnected from any NAT/IGW route.

## Registered SMS Provider IPs & What Makes Them Change
* Rahbar registers the **Elastic IP address(es)** attached to the NAT Gateway(s) (`eipalloc` public IPv4 address), **not** EC2 instance private/public IPs.
* Replacing or scaling app EC2 instances does **not** change the NAT Elastic IP. The registered IP changes only if the Elastic IP is released/reallocated, the NAT Gateway is deleted/recreated with a new EIP, or additional AZ NAT Gateways are added.

## Monthly Cost Comparison (`ap-south-1`, `Project=bootcamp`, `Owner=bashir`, `Env=lab`)
| Design Option | Hourly / Fixed Cost | Data Processing | AZ Failure Behavior | Operational Effort |
| --- | --- | --- | --- | --- |
| **1. Single-AZ NAT Gateway + 1 EIP (Chosen)** | NAT GW hourly + 1 EIP (~$0.005/hr) | Per-GB NAT processed | Outbound NAT fails if hosting AZ (`1a`) fails | Low |
| **2. Multi-AZ NAT Gateways (3 NAT GWs + 3 EIPs)** | 3x NAT GW hourly + 3x EIPs | Per-GB NAT processed | Survives single-AZ loss within surviving AZs | Medium |
| **3. Regional / Multi-AZ NAT Gateway mode** | Regional/multi-AZ NAT pricing | Per-GB NAT processed | Resilient across AZs without manual per-AZ NAT wiring | Low–Medium |
