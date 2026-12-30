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

The planned infrastructure consists of one Nginx gateway and two
backend EC2 instances inside a Terraform-managed network.

Application backups will be stored in a private, versioned S3 bucket.
Terraform state will be handled separately from application backups.

The final architecture diagram will document actual resource names,
network boundaries, traffic direction and security controls.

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
