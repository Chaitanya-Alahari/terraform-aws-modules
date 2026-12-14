# terraform-aws-modules

Reusable **Terraform modules** for a highly available web tier on AWS: a VPC with public and private subnets across two Availability Zones, and an Application Load Balancer in front of an Auto Scaling Group running in the private subnets.

> Demo / learning project. It uses only generic example values, no client or employer code.

## Architecture

```mermaid
flowchart LR
  U[Internet] --> ALB[Application Load Balancer<br/>public subnets]
  ALB --> ASG[Auto Scaling Group<br/>private subnets, 2 AZs]
  ASG --> NAT[NAT Gateway] --> IGW[Internet Gateway]
```

## Structure

```
modules/
  vpc/   VPC, public and private subnets, IGW, NAT gateway, route tables
  web/   ALB, target group, security groups, launch template, Auto Scaling Group
envs/
  dev/   Example environment that wires both modules together
```

## What it demonstrates

- **Modular design:** small modules with typed variables and outputs, reused by each environment
- **Network isolation:** instances run in private subnets and accept traffic only from the ALB security group
- **High availability:** subnets and instances span two AZs, with ELB health checks and rolling instance refresh
- **Security basics:** IMDSv2 enforced, least-open security groups
- **Safe operations:** remote state with locking is provided as a commented backend block

## Usage

```bash
cd envs/dev
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out tfplan
terraform apply tfplan
```

When apply finishes, open the `alb_dns_name` output in a browser. Each refresh shows a different instance hostname.

Clean up to avoid charges (the NAT gateway and ALB are billed hourly):

```bash
terraform destroy
```

## Notes

- Default region is `ap-south-1`. Change it in `envs/dev/variables.tf`.
- Needs AWS credentials with permission to create VPC, EC2, ELB and Auto Scaling resources.
- The NAT gateway is a single shared one to keep the demo cheap. Use one per AZ for production.
- HTTPS is not configured. For a real service, add an ACM certificate and an HTTPS listener.
- Needs Terraform 1.5 or newer.
