
# Assignment 02: AWS Multi-Tier Web Infrastructure using Terraform

## 1. Project Overview

This project implements a multi-tier web infrastructure on AWS using Terraform.

The infrastructure consists of one Nginx reverse proxy server and three Apache backend servers. Nginx distributes incoming requests between two primary backend servers and uses a third server as a backup.

The project demonstrates infrastructure automation, load balancing, caching, HTTPS, failover, custom error pages, request rate limiting, and backend health monitoring.

AWS Region: ap-southeast-1 (Singapore)

## 2. Architecture Diagram

```text
                 Internet
                    |
                    |
                HTTPS :443
                    |
                    v
              Nginx EC2
             Reverse Proxy
                    |
             Load Balancing
                    |
             +------+------+
             |             |
             v             v
          Web-1           Web-2
         Primary         Primary
             |             |
             +------+------+
                    |
              Backup Failover
                    |
                    v
                  Web-3
                  Backup

          Health Monitoring
             Every 30 sec
```

## 3. Prerequisites

The following tools and services are required:

- AWS Academy / Assigned AWS account
- Terraform
- AWS CLI
- Git and GitHub
- Ubuntu terminal or Git Bash
- SSH client
- AWS EC2 key pair
- Amazon Linux 2023 AMI

## 4. Project Structure

The project contains reusable Terraform modules and configuration scripts.

- main.tf: Root infrastructure configuration.
- variables.tf: Input variable declarations.
- outputs.tf: Infrastructure output values.
- locals.tf: Local values and naming conventions.
- terraform.tfvars.example: Example variable values.
- modules/networking/: VPC networking configuration.
- modules/security/: Security group configuration.
- modules/webserver/: EC2 instance configuration.
- scripts/: Server installation and monitoring scripts.

## 5. VPC and Networking Configuration

The VPC is created in the root main.tf file.

The VPC ID and default route table ID are passed from the root module to the networking module using module input variables.

The networking module creates a public subnet and an Internet Gateway.

The Internet Gateway is attached to the VPC.

The public subnet uses the VPC's main route table. A default route (0.0.0.0/0) sends internet-bound traffic through the Internet Gateway.

This configuration allows the EC2 instances in the public subnet to communicate with the internet, subject to their security group and network settings.

## 6. Security Group Rules

### Nginx Security Group

- SSH (TCP 22): Restricted to the authorized administration IP.
- HTTP (TCP 80): Used for HTTP access and redirection.
- HTTPS (TCP 443): Allows secure client access.
- Outbound: Allows required outgoing connections.

### Apache Backend Security Group

- SSH (TCP 22): Restricted to authorized administration access.
- HTTP (TCP 80): Allowed from the Nginx security group.
- Backend HTTP is not publicly accessible.

## 7. Backend Server Configuration

Three Apache backend EC2 instances are deployed.

- Web-1: Primary backend.
- Web-2: Primary backend.
- Web-3: Backup backend.

Apache is installed and configured through EC2 User Data.

Each backend provides a response identifying its server name and role.

## 8. Nginx Configuration

Nginx is configured as a reverse proxy.

Its main features include:

- HTTPS using an SSL certificate.
- Load balancing between primary backends.
- Backup server failover.
- Response caching.
- Custom 404, 502 and 503 error pages.
- Request rate limiting.
- HTTP 429 rejection responses.
- Security response headers.

## 9. Backend Health Monitoring

A shell script checks backend HTTP availability every 30 seconds.

It records the backend name, HTTP status, timestamp and health status.

The script detects unavailable backends and records failures in the health log.

Health log location:

/var/log/assignment02/health.log

## 10. Testing and Verification

The following tests are performed:

1. Verify Nginx access.
2. Verify Apache backend responses.
4. Verify cache MISS and HIT.
5. Stop primary backends and test backup activation.
6. Restore primary backend services.
10. Verify backend health monitoring.

Actual test results and screenshots are included in the assignment report.
The backup test demonstrates that the backup Apache server can handle requests when both primary backend servers are unavailable.

However, the infrastructure uses a single Nginx proxy in one Availability Zone.

If the proxy instance or its Availability Zone fails, the application may become unavailable. Therefore, this design does not provide complete high availability.

## 12. Deployment Instructions

Initialize Terraform:

```bash
terraform init
```

Validate configuration:

```bash
terraform validate
```

Review deployment plan:

```bash
terraform plan
```

Deploy infrastructure:

```bash
terraform apply
```

Display outputs:

```bash
terraform output
```

## 13. Logs and Troubleshooting

Nginx access log:

/var/log/nginx/access.log

Nginx error log:

/var/log/nginx/error.log

Backend health log:

/var/log/assignment02/health.log

Check Nginx:

```bash
sudo nginx -t
sudo systemctl status nginx
```

Check Apache:

```bash
sudo systemctl status httpd
```

If Nginx returns 502, verify backend private IPs, security group rules and Apache service status.

## 14. Backup and Cleanup

After all tests and evidence collection, remove the AWS infrastructure using:

```bash
terraform destroy
```

Verify that the Terraform state contains no managed resources.

Also verify that the assignment EC2 instances, VPC, subnet, route table and Internet Gateway have been removed.

## 15. Conclusion

This project demonstrates how Terraform can automate AWS infrastructure deployment and how Nginx can provide reverse proxy functionality, load balancing, caching, failover, HTTPS, error handling and rate limiting.

Backend health monitoring provides additional visibility into server availability.

The final cleanup confirms that the deployed assignment resources have been removed.

## 11. Backup Test and Availability Limitation

7. Verify HTTPS.
8. Test custom 404 and 502 error pages.
9. Test HTTP 429 rate limiting.

