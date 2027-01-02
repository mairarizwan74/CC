# Project 9 – Web Infrastructure Disaster Recovery and Restore Validation

## 1. Project Overview

This project implements a recoverable Nginx web service using Terraform,
Ansible, Bash automation, AWS EC2 and a private Amazon S3 backup bucket.

The project demonstrates how a web infrastructure can be rebuilt after
the compute tier is destroyed and how application data can be restored
and validated using SHA-256 checksums.

## 2. Project Objectives

- Provision a VPC, gateway and two backend EC2 instances using Terraform.
- Configure web infrastructure using Ansible.
- Back up application content and selected Nginx configuration.
- Store versioned backup archives in private S3 storage.
- Rebuild compute infrastructure after a simulated disaster.
- Restore and validate application content.
- Record and evaluate RTO and RPO.

## 3. Technology Stack

- Ubuntu Linux
- Git and GitHub
- Terraform
- Ansible
- Bash
- AWS CLI
- Amazon EC2
- Amazon S3
- Nginx

## 4. Repository Structure

- terraform/: Terraform infrastructure configuration.
- terraform/modules/network/: VPC, subnet and routing resources.
- terraform/modules/gateway/: Nginx gateway infrastructure.
- terraform/modules/backends/: Backend EC2 infrastructure.
- terraform/modules/backup_bucket/: Private S3 backup bucket.
- ansible/roles/web/: Web server configuration and application deployment.
- ansible/roles/backup/: Application backup tasks.
- ansible/roles/restore/: Application restoration and validation tasks.
- scripts/: Backup, rebuild and restore automation scripts.
- backups/: Example backup manifest.
- screenshots/: Evidence captured during project implementation.
- docs/: Project runbook and operational documentation.
- report/: Final project report.

## 5. Architecture

The deployed infrastructure consists of one Nginx gateway and two
backend EC2 instances inside a Terraform-managed AWS network.

Application backups are stored in a private, versioned S3 bucket.
Terraform state will be handled separately from application backups.

```text
                    Internet
                       |
                       v
                Nginx Gateway
                       |
                Reverse Proxy
                       |
              -------------------
              |                 |
              v                 v
          Backend 1         Backend 2
          Nginx Server      Nginx Server
              |                 |
              -------------------
                       |
                 Application
                  Version 1.0

             Backup and Restore
                 Bash Scripts
                       |
                       v
               Private Amazon S3
               Versioned Backups

       Terraform provisions AWS infrastructure
       Ansible configures all three EC2 servers

## 6. Deployment and Recovery Workflow

1. Provision infrastructure using Terraform.
2. Configure servers and deploy the application using Ansible.
3. Create an application backup and SHA-256 manifest.
4. Upload the backup archive to private S3.
5. Destroy only the compute tier for the disaster drill.
6. Recreate compute infrastructure using Terraform.
7. Restore the selected backup using Ansible and Bash.
8. Validate checksums, application health, RTO and RPO.

## 7. Security

- Never commit AWS credentials or private keys.
- Never commit Terraform state or real tfvars files.
- Block public access to the S3 backup bucket.
- Keep Terraform state separate from application backups.
- Restore only an explicitly selected backup object.
- Validate Nginx configuration before reload.

## 8. Verification

The project will verify application health, restored application
version, SHA-256 checksums and recovery measurements.

## 9. Cleanup

After collecting project evidence, all project-owned chargeable
AWS resources will be destroyed and their removal verified.

## 10. Terraform Implementation

Terraform provisions and manages the AWS infrastructure using reusable modules.

| Module | Responsibility |
|---|---|
| network | VPC, subnet, Internet Gateway, route table and security groups |
| gateway | Nginx gateway EC2 instance |
| backends | Two backend EC2 instances |
| backup_bucket | Private S3 bucket for backup archives |

Important Terraform variables include AWS region, project name, VPC CIDR, subnet CIDR, availability zone, administrator CIDR, bucket name, key pair name and EC2 instance type.

Terraform outputs include the VPC ID, gateway public and private IP addresses, backend private IP addresses and backup bucket name.

The project uses local Terraform state. State files and real terraform.tfvars files must not be committed to GitHub.

## 11. Ansible Implementation

Ansible configures all three EC2 instances through the web role.

The main playbook is:

`ansible/playbooks/site.yml`

The web role performs the following tasks:

- Updates the package cache.
- Installs Nginx.
- Deploys the application page on backend servers.
- Configures backend Nginx.
- Configures the gateway reverse proxy.
- Enables and starts the Nginx service.

The generated inventory is created using Terraform outputs and is environment-specific.

## 12. Bash Automation

The project includes five automation scripts:

| Script | Purpose |
|---|---|
| backup.sh | Creates, uploads and verifies backup archives |
| rebuild.sh | Recreates the compute infrastructure and configures servers |
| restore.sh | Downloads and validates a backup, then restores the application |
| generate-inventory.sh | Generates Ansible inventory from Terraform outputs |
| verify-manifest.sh | Verifies application integrity using SHA-256 |

The backup script uploads archives and checksum files to S3. The restore script validates the archive and application checksum before deploying the restored application.

The rebuild script was implemented but was not executed as one complete command during the recorded disaster recovery exercise. The recovery exercise used reviewed Terraform plans followed by separate inventory generation and Ansible commands.

## 13. Testing and Verification

The following tests were completed:

| Test | Result |
|---|---|
| Terraform infrastructure deployment | PASS |
| Ansible server configuration | PASS |
| Ansible idempotency test | PASS |
| Nginx health endpoint | PASS |
| Application Version 1.0 | PASS |
| Backup archive creation | PASS |
| S3 upload and download verification | PASS |
| SHA-256 checksum validation | PASS |
| Compute infrastructure destruction | PASS |
| Compute infrastructure recreation | PASS |
| Application restoration | PASS |
| Final application health check | PASS |

## 14. Recovery Metrics

Recorded execution times:

| Operation | Duration |
|---|---:|
| Backup execution | 11 seconds |
| Restore test 1 | 66 seconds |
| Restore test 2 | 72 seconds |

The latest verified recovery point was:

`20270102T110706Z`

The recorded restore duration measures the restore script execution. A complete end-to-end RTO, including infrastructure rebuilding, was not separately measured.

## 15. Security and Limitations

Security measures implemented:

- S3 public access is blocked.
- S3 bucket versioning is enabled.
- S3 server-side encryption is enabled.
- SSH access is restricted through security group rules.
- Backend inbound traffic is restricted to the gateway security group.
- EC2 root volumes are encrypted.
- IMDSv2 is required.
- Backup archives are verified using SHA-256.
- Private keys and real credentials are excluded from the repository.

Known limitations:

- The architecture has one gateway, creating a single point of failure.
- The deployment uses one availability zone.
- Backend instances are assigned public IP addresses, although inbound access is restricted by security groups.
- Terraform uses local state without remote state locking.
- No database, autoscaling group or managed load balancer is included.
- Cross-region backup replication is not implemented.
- A complete end-to-end RTO was not measured.

## 16. Troubleshooting

Terraform:
- Verify AWS CLI credentials and selected region.
- Run Terraform initialization from the Terraform directory.
- Review the plan before applying infrastructure changes.

SSH and Ansible:
- Verify that EC2 instances are running.
- Check SSH key permissions.
- Check security group rules.
- Regenerate inventory after rebuilding instances.

Backup and Restore:
- Verify the S3 bucket and archive name.
- Confirm that the archive and checksum files exist.
- Check the SHA-256 checksum.
- Confirm that the Ansible inventory contains the current servers.

## 17. Rollback and Recovery

If the application needs to be restored:

1. Select a previously verified backup archive.
2. Run the restore script with the archive name.
3. Allow the script to verify the archive and application checksum.
4. Verify Ansible configuration.
5. Check the gateway health endpoint and application page.

Example:

`./scripts/restore.sh project9-backup-20270102T110706Z.tar.gz`

Review Terraform plans before making infrastructure changes.

## 18. Screenshots and Evidence

The screenshots directory should contain the required project evidence in official task order.

Evidence includes:

- Part 1: Project structure, Git history, pull request and Git ignore.
- Part 2: Terraform code and execution results.
- Part 3: Ansible configuration and automation results.
- Part 4: Backup validation and disaster recovery before-and-after evidence.
- Part 5: Final documentation, working demonstration, Terraform destruction and AWS cleanup.

Only genuine screenshots of completed operations should be submitted.

## 19. Cost Control and Cleanup

Before final cleanup:

1. Capture all required screenshots.
2. Save the final README and PDF report.
3. Preserve required source code and recovery evidence.
4. Review Terraform resources and workspaces.
5. Safely remove S3 objects and object versions when required.
6. Run Terraform destroy for every project environment and workspace.
7. Verify removal of EC2 instances, EBS volumes, security groups, networking resources and S3 resources.
8. Check AWS for any remaining chargeable project resources.

The S3 bucket uses `force_destroy = false`, so its objects and versions must be removed before Terraform can delete the bucket.

Do not destroy resources before all required evidence has been saved.

## 20. Conclusion

This project demonstrates a web infrastructure disaster recovery workflow using AWS, Terraform, Ansible and Bash automation.

The compute infrastructure was destroyed and recreated during the recovery exercise. The application was restored from a verified S3 backup, and final checks confirmed application availability and file integrity.

The project demonstrates practical skills in infrastructure as code, configuration management, backup verification, disaster recovery and cloud resource management.
