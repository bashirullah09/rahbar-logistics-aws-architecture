# Task I1 Acceptance Evidence

## 1. Root has MFA and no access keys (two independent sources)
* **Command 1:** `aws iam get-account-summary --query 'SummaryMap.{RootMFA:AccountMFAEnabled,RootKeys:AccountAccessKeysPresent}'`
  * **Output:** `{"RootMFA": 1, "RootKeys": 0}`
  * **Proof:** Account summary confirms root MFA is enabled (`1`) and zero root access keys exist (`0`).
* **Command 2:** `aws iam generate-credential-report && aws iam get-credential-report ...`
  * **Output:** `<root_account>,true,N/A`
  * **Proof:** The IAM credential report independently confirms `mfa_active=true` and no active access key (`N/A`) on the root account.

## 2. Daily admin work happens through a named, non-root identity
* **Command:** `aws sts get-caller-identity`
  * **Output:** `"Arn": "arn:aws:iam::169676386227:user/bashir"`
  * **Proof:** CLI operations execute under the named IAM user `bashir` rather than the root user.

## 3. Root sign-in notification
* **Command:** `aws events list-targets-by-rule --region ap-south-1 --rule bootcamp-i1-root-signin-rule`
  * **Output:** Target ARN `arn:aws:sns:ap-south-1:169676386227:bootcamp-i1-root-signin-alert`
  * **Proof:** Root console sign-in events match the EventBridge rule and forward to the SNS email alert topic (`bashirinam09@gmail.com`).

## 4. Shared resources outside the account
* **Command:** `aws accessanalyzer list-findings --region ap-south-1 --analyzer-arn <ANALYZER_ARN>`
  * **Output:** `{"findings": []}`
  * **Proof:** Account-level IAM Access Analyzer reports zero unreviewed external access findings in `ap-south-1`.

## 5. Monthly budget alert for the finance manager
* **Command:** `aws budgets describe-budgets --region us-east-1 --account-id 169676386227 --query 'Budgets[].{BudgetName:BudgetName,Limit:BudgetLimit.Amount}'`
  * **Output:** `[{"BudgetName": "bootcamp-i1-monthly-spend", "Limit": "10.0"}]`
  * **Proof:** A monthly $10.0 cost budget with an 80% email alert is configured for `bashirinam09@gmail.com`.
