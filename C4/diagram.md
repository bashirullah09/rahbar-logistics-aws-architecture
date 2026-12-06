# Task C4 Diagram — Volume Backup & Cross-Region Copy (ap-south-1 -> ap-southeast-1)

- [DB Volume (ap-south-1)]
  ---> [Snapshot (ap-south-1)]
        |-- Restore to new volume (ap-south-1)
        |-- Copy Snapshot ---> [Snapshot Copy (ap-southeast-1)]
