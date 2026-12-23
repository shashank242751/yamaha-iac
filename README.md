# Yamaha MyBenefits — AWS Infrastructure as Code (Terraform)

This repository contains the **Terraform** Infrastructure as Code (IaC) for the **Yamaha MyBenefits** platform on AWS, supporting 4 isolated environments: **`dev`**, **`test`**, **`stage`**, and **`prod`**.

---

## What is Terraform? (Beginner's Guide)

**Terraform** is a tool that lets you create, update, and delete cloud infrastructure (servers, databases, networks, firewalls) using **code** instead of clicking around in the AWS Console.

- **Why use it?**
  - **Repeatable:** You can spin up identical `dev`, `test`, `stage`, and `prod` environments without manual mistakes.
  - **Version Controlled:** Every infrastructure change is tracked in Git.
  - **State Management:** Terraform remembers what it created in a **state file** (`terraform.tfstate`). We store this state remotely in **AWS S3** with **DynamoDB locking** so team members don't overwrite each other's changes.

### Basic Terraform Workflow
1. `terraform init` — Downloads the AWS provider plugins and connects to the remote S3 state.
2. `terraform plan` — Shows a preview of what AWS resources will be created, changed, or destroyed (safe, makes no changes).
3. `terraform apply` — Actually creates/updates the resources in AWS.
4. `terraform destroy` — Deletes all resources in that environment.

---

## Repository Structure & File-by-File Explanation

```text
iac/
├── .gitignore                  # Prevents committing .terraform/ cache and .tfstate secrets
├── README.md                   # This documentation file
├── bootstrap/
│   └── main.tf                 # One-time setup for S3 state bucket & DynamoDB lock table
├── modules/                    # Reusable building blocks shared by all 4 environments
│   ├── network/main.tf         # VPC, Subnets, Internet Gateway, NAT Gateway, Route Tables
│   ├── compute/main.tf         # ECR (Docker registry), ECS Fargate, Application Load Balancer
│   ├── data/main.tf            # KMS Encryption, RDS PostgreSQL, ElastiCache Redis, S3 Bucket
│   ├── edge/main.tf            # CloudFront CDN + AWS WAFv2 (Firewall / Rate Limiting)
│   ├── ingestion/main.tf       # API Gateway (CRM Webhooks), SQS + DLQ, EventBridge, SNS
│   └── monitoring/main.tf      # CloudWatch Log Groups & High-CPU Alarms
└── environments/               # 4 isolated environments using the shared modules
    ├── dev/                    # Development environment
    ├── test/                   # Testing / QA environment
    ├── stage/                  # Staging (pre-production) environment
    └── prod/                   # Production environment
```

### 1. `bootstrap/main.tf` (Remote State Management)
Before deploying any environment, Terraform needs a safe place to store its state files:
- **S3 Bucket (`yamaha-mybenefits-terraform-state`)**: Stores `dev/terraform.tfstate`, `test/terraform.tfstate`, `stage/terraform.tfstate`, and `prod/terraform.tfstate` with versioning and AES256 encryption enabled.
- **DynamoDB Table (`yamaha-mybenefits-terraform-locks`)**: Prevents two people from running `terraform apply` on the same environment at the same time.

### 2. `modules/` (Shared Infrastructure Building Blocks)
Instead of copying and pasting code 4 times, all environments call these 6 reusable modules:

- **`modules/network/main.tf`**:
  - Creates the **VPC** (isolated private network).
  - Splits it into **Public Subnets** (for the Load Balancer), **Private Subnets** (for the Backend App & Redis), and **Database Subnets** (for PostgreSQL).
  - Sets up **Internet Gateway** and **NAT Gateways** (1 NAT in `dev`/`test` to save cost; Multi-AZ NAT in `stage`/`prod` for high availability).
- **`modules/compute/main.tf`**:
  - **ECR Repository**: Stores Docker images for the NestJS backend.
  - **ALB (Application Load Balancer)**: Receives incoming HTTP traffic and forwards it to the backend containers on port `3000` (health check at `/health`).
  - **ECS Fargate Cluster & Service**: Runs the backend Docker containers serverless (no EC2 servers to manage).
- **`modules/data/main.tf`**:
  - **KMS Key**: Encrypts the database and S3 files.
  - **RDS PostgreSQL**: Managed PostgreSQL 16 database with auto-managed master password in AWS Secrets Manager.
  - **ElastiCache Redis**: Encrypted (at-rest & in-transit) Redis replication group with Multi-AZ failover in `stage`/`prod`.
  - **S3 Assets Bucket**: KMS-encrypted, private bucket for images and static files.
- **`modules/edge/main.tf`**:
  - **AWS WAFv2**: Web Application Firewall with IP rate limiting and AWS Managed Rules (Common + SQLi).
  - **CloudFront**: Global CDN in front of the ALB, enforcing HTTPS.
- **`modules/ingestion/main.tf`**:
  - **API Gateway (`POST /webhooks/registrations/{region}`)**: Receives real-time product registration webhooks from regional CRMs (EU, Japan, Australia, Canada, US).
  - **SQS Queue + Dead-Letter Queue (DLQ)**: KMS-encrypted queues for batch CRM syncs and failure retries.
  - **EventBridge Rule**: Triggers scheduled batch syncs every 15 minutes.
  - **SNS Topic**: Sends alerts to admins (e.g., low voucher inventory or high CPU).
- **`modules/monitoring/main.tf`**:
  - **CloudWatch Log Group**: Stores ECS container logs (retention: 7 days in `dev` up to 90 days in `prod`).
  - **CloudWatch Alarms**: Triggers SNS alerts for ECS high CPU, RDS high CPU, ALB 5xx errors, and SQS DLQ depth.

### 3. `environments/<env>/` (`dev`, `test`, `stage`, `prod`)
Each environment folder has the exact same 4 files:
- **`backend.tf`**: Tells Terraform which S3 key to use (e.g., `dev/terraform.tfstate` vs `prod/terraform.tfstate`).
- **`main.tf`**: Connects the 6 modules together.
- **`terraform.tfvars`**: Environment-specific settings (VPC CIDR, instance sizes, Multi-AZ, deletion protection).
- **`outputs.tf`**: Cleanly prints important endpoints (CloudFront URL, ALB DNS, DB endpoint, Webhook API URL) after `terraform apply`.

| Setting | `dev` | `test` | `stage` | `prod` |
| :--- | :--- | :--- | :--- | :--- |
| **VPC CIDR** | `10.10.0.0/16` | `10.20.0.0/16` | `10.30.0.0/16` | `10.40.0.0/16` |
| **NAT Gateways** | Single (cost-saving) | Single (cost-saving) | Multi-AZ | Multi-AZ (3 AZs) |
| **ECS Tasks** | 1 (`256` CPU / `512` MB) | 1 (`256` CPU / `512` MB) | 2 (`512` CPU / `1024` MB) | 3 (`1024` CPU / `2048` MB) |
| **RDS PostgreSQL** | `db.t4g.micro` (Single-AZ) | `db.t4g.micro` (Single-AZ) | `db.t4g.small` (Multi-AZ) | `db.r6g.large` (Multi-AZ) |
| **Deletion Protection** | `false` | `false` | `false` | `true` |
| **Log Retention** | 7 days | 14 days | 30 days | 90 days |

---

## How to Deploy

### Prerequisites
- [Terraform](https://developer.hashicorp.com/terraform/downloads) `>= 1.5.0`
- [AWS CLI](https://aws.amazon.com/cli/) configured (`aws configure`) with permissions to create VPC, ECS, RDS, S3, CloudFront, etc.

### Step 1: Bootstrap Remote State (Run Once)
```powershell
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply
```

### Step 2: Deploy an Environment (e.g., `dev`)
```powershell
terraform -chdir=environments/dev init
terraform -chdir=environments/dev plan
terraform -chdir=environments/dev apply
```
To deploy `test`, `stage`, or `prod`, replace `dev` with the environment name.
