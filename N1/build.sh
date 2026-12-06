#!/usr/bin/env bash
set -euo pipefail

python3 - << 'PY'
import ipaddress

networks = {
    "office-lan": ipaddress.ip_network("192.168.0.0/16"),
    "partner-vpc": ipaddress.ip_network("10.100.0.0/16"),
    "mumbai-dev": ipaddress.ip_network("10.10.0.0/16"),
    "mumbai-staging": ipaddress.ip_network("10.20.0.0/16"),
    "mumbai-prod": ipaddress.ip_network("10.30.0.0/16"),
    "mumbai-shared": ipaddress.ip_network("10.40.0.0/16"),
    "singapore-dev": ipaddress.ip_network("10.50.0.0/16"),
    "singapore-staging": ipaddress.ip_network("10.60.0.0/16"),
    "singapore-prod": ipaddress.ip_network("10.70.0.0/16"),
    "singapore-shared": ipaddress.ip_network("10.75.0.0/16"),
}

names = list(networks.keys())
overlaps = []
for i in range(len(names)):
    for j in range(i + 1, len(names)):
        a, b = networks[names[i]], networks[names[j]]
        if a.overlaps(b):
            overlaps.append((names[i], str(a), names[j], str(b)))

assert not overlaps, f"Found overlaps: {overlaps}"

# Split mumbai-dev (10.10.0.0/16) into 3 AZs x 3 tiers (Public /24, App /20, DB /24)
vpc = ipaddress.ip_network("10.10.0.0/16")
subnets = []
for az_idx, az in enumerate(["ap-south-1a", "ap-south-1b", "ap-south-1c"]):
    base = az_idx * 32  # each AZ gets a /19 slice (32 /24s = 8192 IPs)
    pub = ipaddress.ip_network(f"10.10.{base}.0/24")
    app = ipaddress.ip_network(f"10.10.{base + 16}.0/20")
    db  = ipaddress.ip_network(f"10.10.{base + 8}.0/24")
    subnets.append((az, "public", pub, pub.num_addresses - 5))
    subnets.append((az, "app", app, app.num_addresses - 5))
    subnets.append((az, "db", db, db.num_addresses - 5))

# Verify all subnets inside VPC and non-overlapping with each other
for idx, (az1, t1, n1, _) in enumerate(subnets):
    assert n1.subnet_of(vpc)
    assert n1.num_addresses - 5 >= 2000 if t1 == "app" else True
    for az2, t2, n2, _ in subnets[idx + 1:]:
        assert not n1.overlaps(n2), f"Subnet overlap: {n1} vs {n2}"

print("OVERLAP_CHECK: PASSED (0 overlaps across all 10 planned/external CIDRs)")
print("\n=== SAMPLE VPC SUBNET SPLIT: mumbai-dev (10.10.0.0/16) ===")
for az, tier, cidr, usable in subnets:
    print(f"{az:12s} | {tier:6s} | {str(cidr):18s} | usable_ips={usable}")
PY
