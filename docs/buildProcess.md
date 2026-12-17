
## FOundations
account guardrails - turn on MFA for the root account, create an admin IAM user for daily work and create a monthly AWS budget with an email alert

remote state bucket  - small terraform config with local state, that creates one S3 bucket for terraform state: versioning on, encryption on, public access blocked.