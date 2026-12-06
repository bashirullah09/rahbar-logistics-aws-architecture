# Task C9 Diagram — Timed DR Drill (RTO / RPO Stopwatch)

- [Simulated Primary Failure in ap-south-1]
  ---> [Stopwatch Start -> Recovery / Failover in ap-southeast-1]
  ---> [Health Verified -> Stopwatch Stop -> Record RTO & RPO]
  ---> [./teardown.sh Cleanup]
