# Task C1 Acceptance Evidence

## Default Encryption & IMDSv2 Verification (`ap-south-1`)
* **Command:** `./build.sh | cat`
  * **Output:** `CREATED INST_ID=i-042f068c112f9f2b4 EBS_ENC_DEFAULT=True VOL_ID=vol-05a4eec31561f5890 VOL_ENC=True IMDS_TOKENS=required`
  * **Proof:** EBS encryption by default is enabled in `ap-south-1` (`EBS_ENC_DEFAULT=True`), the newly attached EBS volume (`vol-05a4eec31561f5890`) is encrypted (`VOL_ENC=True`), and the compliant instance (`i-042f068c112f9f2b4`) enforces IMDSv2 (`HttpTokens=required`) while any `bootcamp-c1-bad` test instance is cleaned up during teardown.

## Cleanup Proof
* **Command:** `./teardown.sh | cat`
  * **Output:** `TEARDOWN TASK C1 COMPLETE`
  * **Proof:** Terminated C1 test instances and waited until termination completed.
