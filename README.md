# Multi-Environment AWS Infrastructure Provisioning with Terraform

![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazonaws&logoColor=white)

A modular **Infrastructure as Code (IaC)** project that provisions isolated **dev** and **prod** environments on AWS from a single Terraform codebase. Each environment gets its own VPC, EC2 instance and IAM users and groups. The building blocks are reusable modules, so both environments are created the same way.

---

## Features

- **Modular design**: reusable `iam` and `ec2` modules, plus the community [`terraform-aws-modules/vpc`](https://registry.terraform.io/modules/terraform-aws-modules/vpc/aws) module.
- **Environment isolation**: dev and prod use separate VPCs with address ranges that don't overlap (`10.0.0.0/16` and `10.1.0.0/16`).
- **High availability**: public and private subnets spread across **2 Availability Zones** (`us-east-1a`, `us-east-1b`).
- **Secure networking**: a NAT Gateway lets private subnets reach the internet without being reachable from it.
- **Role-based access control**: IAM users, groups and AWS managed policies, with tighter access in dev and broader access in prod.
- **Single-command deployment**: each environment is provisioned with `terraform apply`.

---

## Architecture

```mermaid
flowchart TB
    subgraph Repo["Terraform Codebase"]
        M1["modules/iam"]
        M2["modules/ec2"]
        M3["terraform-aws-modules/vpc"]
    end

    Repo --> DEV
    Repo --> PROD

    subgraph DEV["Dev Environment (10.0.0.0/16)"]
        D1["2 Public Subnets"] --> D3["EC2 (t2.micro)"]
        D2["2 Private Subnets"] --> DN["NAT Gateway"]
        DI["IAM: dev-group + 3 users"]
    end

    subgraph PROD["Prod Environment (10.1.0.0/16)"]
        P1["2 Public Subnets"] --> P3["EC2 (t2.micro)"]
        P2["2 Private Subnets"] --> PN["NAT Gateway"]
        PI["IAM: prod-group + 3 users"]
    end
```

---

## Project Structure

```
.
├── environments/
│   ├── dev/
│   │   ├── main.tf          # Wires IAM, VPC and EC2 modules for dev
│   │   ├── variables.tf     # Region, VPC CIDR, AMI, instance type
│   │   └── outputs.tf       # VPC ID, subnet count, EC2 ID, IAM users
│   └── prod/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── modules/
    ├── ec2/                 # Reusable EC2 instance module
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── iam/                 # Reusable IAM users/groups/policies module
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

---

## Environment Comparison

| Resource            | Dev                          | Prod                        |
|---------------------|------------------------------|-----------------------------|
| VPC CIDR            | `10.0.0.0/16`                | `10.1.0.0/16`               |
| Public subnets      | `10.0.1.0/24`, `10.0.2.0/24` | `10.1.1.0/24`, `10.1.2.0/24` |
| Private subnets     | `10.0.3.0/24`, `10.0.4.0/24` | `10.1.3.0/24`, `10.1.4.0/24` |
| Availability Zones  | `us-east-1a`, `us-east-1b`   | `us-east-1a`, `us-east-1b`  |
| EC2 instance        | `t2.micro`                   | `t2.micro`                  |
| IAM group           | `dev-group`                  | `prod-group`                |
| Group policy        | `AmazonS3ReadOnlyAccess`     | `AmazonS3FullAccess`        |
| User policy (user 3)| `AmazonEC2ReadOnlyAccess`    | `AmazonEC2FullAccess`       |

---

## Modules

### `modules/iam`
Creates IAM users, adds the first two users to a group with a group policy, and attaches a policy directly to the third user.

| Input              | Type           | Description                            |
|--------------------|----------------|----------------------------------------|
| `users`            | `list(string)` | IAM user names (3 expected)            |
| `group_name`       | `string`       | Name of the IAM group                  |
| `group_policy_arn` | `string`       | Managed policy ARN for the group       |
| `user_policy_arn`  | `string`       | Managed policy ARN for the third user  |

**Outputs:** `user_names`, `group_name`

### `modules/ec2`
Launches an EC2 instance in the given subnet.

| Input           | Description               |
|-----------------|---------------------------|
| `ami`           | AMI ID                    |
| `instance_type` | EC2 instance type         |
| `subnet_id`     | Subnet to launch into     |

**Outputs:** `instance_id`

---

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.0
- An AWS account and [AWS CLI](https://aws.amazon.com/cli/) configured with credentials (`aws configure`)
- IAM permissions to create VPC, EC2 and IAM resources

---

## Usage

Deploy the **dev** environment:

```bash
cd environments/dev
terraform init
terraform plan
terraform apply
```

Deploy the **prod** environment:

```bash
cd environments/prod
terraform init
terraform plan
terraform apply
```

Override defaults if needed:

```bash
terraform apply -var="instance_type=t3.micro" -var="region=us-east-1"
```

Tear down an environment:

```bash
terraform destroy
```

> ⚠️ **Cost note:** NAT Gateways are billed per hour. Run `terraform destroy` when you're done to avoid charges.

---

## Outputs

After `terraform apply`, each environment prints:

| Output            | Description                       |
|-------------------|-----------------------------------|
| `vpc_id`          | ID of the created VPC             |
| `subnet_count`    | Number of public subnets          |
| `ec2_instance_id` | ID of the EC2 instance            |
| `iam_users`       | List of IAM users created         |
| `region`          | AWS region deployed to            |

---

## Tech Stack

**Terraform** · **AWS VPC** · **AWS EC2** · **AWS IAM** · **NAT Gateway** · **Infrastructure as Code**
