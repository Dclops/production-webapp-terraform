\# 🚀 Production Web Application Infrastructure with Terraform



!\[Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge\&logo=terraform\&logoColor=white)

!\[AWS](https://img.shields.io/badge/AWS-%23FF9900.svg?style=for-the-badge\&logo=amazon-aws\&logoColor=white)

!\[Git](https://img.shields.io/badge/git-%23F05033.svg?style=for-the-badge\&logo=git\&logoColor=white)



\## 📋 Project Overview

This Terraform project provisions a \*\*production-ready, highly available, auto-scaling web application infrastructure\*\* on AWS (simulated locally). The architecture follows AWS best practices for security, scalability, and reliability.



\## 👩‍💻 Author

\*\*Aishwarya Rachakonda\*\*

\- GitHub: \[@Dclops](https://github.com/Dclops)

\- Date: February 13, 2026



\## 🏗️ Architecture Components



\### Network Layer (VPC)

\- \*\*VPC\*\* with CIDR 10.0.0.0/16

\- \*\*Public Subnets\*\* across 3 Availability Zones (10.0.1.0/24, 10.0.2.0/24, 10.0.3.0/24)

\- \*\*Private Subnets\*\* across 3 Availability Zones (10.0.101.0/24, 10.0.102.0/24, 10.0.103.0/24)

\- \*\*Internet Gateway\*\* for public internet access

\- \*\*NAT Gateway\*\* for private instance internet access

\- \*\*Route Tables\*\* with proper routing rules



\### Load Balancing (ALB)

\- \*\*Application Load Balancer\*\* (internet-facing)

\- \*\*Target Group\*\* with health checks on `/health` endpoint

\- \*\*HTTP Listener\*\* on port 80

\- \*\*HTTPS Listener\*\* on port 443 (simulated SSL certificate)

\- \*\*Security Group\*\* with ingress rules for HTTP/HTTPS



\### Auto Scaling

\- \*\*Launch Template\*\* with Amazon Linux 2

\- \*\*Instance Security Group\*\* allowing HTTP from ALB only

\- \*\*Auto Scaling Group\*\* (Min:2, Desired:2, Max:10)

\- \*\*Scaling Policies\*\* based on CPU utilization

\- \*\*CloudWatch Alarms\*\* for monitoring



\### Application

\- \*\*User Data Script\*\* that installs and configures:

&nbsp; - Nginx as reverse proxy

&nbsp; - Python Flask application

&nbsp; - CloudWatch agent for monitoring

&nbsp; - Instance metadata display



\## 📁 Repository Structure

production-webapp-terraform/

│

├── main.tf # Root module orchestrating all components

├── variables.tf # Variable definitions with validation

├── outputs.tf # Output definitions

├── terraform.tfvars.example # Example variable values

├── .gitignore # Git ignore rules

├── README.md # This file

│

├── modules/ # Reusable Terraform modules

│ ├── vpc/ # VPC module

│ │ ├── main.tf

│ │ ├── variables.tf

│ │ └── outputs.tf

│ │

│ ├── alb/ # Application Load Balancer module

│ │ ├── main.tf

│ │ ├── variables.tf

│ │ └── outputs.tf

│ │

│ └── autoscaling/ # Auto Scaling module

│ ├── main.tf

│ ├── variables.tf

│ ├── outputs.tf

│ └── user-data.sh # EC2 bootstrap script

│

└── outputs/ # Generated infrastructure files (gitignored)



text



\## ✨ Features



\- ✅ \*\*High Availability\*\* - Multi-AZ deployment across 3 Availability Zones

\- ✅ \*\*Auto Scaling\*\* - Dynamic instance scaling based on CPU utilization (2-10 instances)

\- ✅ \*\*Load Balancing\*\* - Application Load Balancer with HTTP/HTTPS listeners

\- ✅ \*\*Security\*\* - Private subnets for instances, security groups with least privilege

\- ✅ \*\*Monitoring\*\* - CloudWatch alarms for auto-scaling triggers

\- ✅ \*\*Infrastructure as Code\*\* - 100% Terraform with modular design

\- ✅ \*\*Version Control\*\* - Git with clean commit history

\- ✅ \*\*Documentation\*\* - Comprehensive comments and README



\## 🚀 Getting Started



\### Prerequisites

\- \[Terraform](https://www.terraform.io/downloads) >= 1.0.0

\- \[Git](https://git-scm.com/downloads)

\- AWS account (for real deployment)



\### Local Setup (Simulation)



```bash

\# Clone the repository

git clone https://github.com/Dclops/production-webapp-terraform.git

cd production-webapp-terraform



\# Copy example variables

cp terraform.tfvars.example terraform.tfvars



\# Initialize Terraform

terraform init



\# See what will be created

terraform plan



\# Apply the configuration

terraform apply



\# View outputs

terraform output

