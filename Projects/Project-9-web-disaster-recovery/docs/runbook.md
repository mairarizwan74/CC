# Project 9 – Disaster Recovery Runbook

## 1. Purpose

This runbook describes the operational procedure for deployment,
backup, disaster simulation, infrastructure rebuilding and restoration.

## 2. Initial Deployment

1. Check AWS authentication and required tools.
2. Run Terraform formatting and validation.
3. Review the Terraform execution plan.
4. Provision the required infrastructure.
5. Configure the gateway and backend servers using Ansible.
6. Verify application health.

## 3. Backup Procedure

1. Identify the application version.
2. Archive application content and selected Nginx configuration.
3. Generate a SHA-256 manifest.
4. Upload the dated archive to private S3.
5. Record the backup object name and timestamp.

## 4. Disaster Recovery Procedure

1. Confirm that a valid backup exists.
2. Destroy only the compute tier.
3. Preserve application backup and Terraform state resources.
4. Recreate compute infrastructure using Terraform.
5. Configure the recreated servers using Ansible.

## 5. Restore Procedure

1. Select the required S3 backup object explicitly.
2. Download and extract the archive.
3. Validate SHA-256 checksums.
4. Test Nginx configuration using nginx -t.
5. Reload Nginx only after successful validation.

## 6. Recovery Verification

Verify the application version, health endpoint and file checksums.
Record actual recovery time (RTO) and recovery point (RPO).

## 7. Final Cleanup

After collecting all evidence, destroy all project-owned AWS resources.
Verify that no project EC2 instances, volumes, security groups,
S3 objects or buckets remain.
