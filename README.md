\# 🚀 Production Web Application Infrastructure with Terraform



\## 📋 Project Overview

This Terraform project provisions a \*\*production-ready, highly available, auto-scaling web application infrastructure\*\* on AWS (simulated locally). The architecture follows AWS best practices for security, scalability, and reliability.



\## 🏗️ Architecture Components

\- \*\*VPC\*\* with CIDR 10.0.0.0/16

\- \*\*Public Subnets\*\* (3 AZs): 10.0.1.0/24, 10.0.2.0/24, 10.0.3.0/24

\- \*\*Private Subnets\*\* (3 AZs): 10.0.101.0/24, 10.0.102.0/24, 10.0.103.0/24

\- \*\*Internet Gateway\*\* for public internet access

\- \*\*NAT Gateway\*\* for private instance internet access

\- \*\*Application Load Balancer\*\* with HTTP/HTTPS listeners

\- \*\*Auto Scaling Group\*\* (Min:2, Max:10, Desired:2)

\- \*\*Security Groups\*\* with least privilege

\- \*\*CloudWatch Alarms\*\* for CPU-based scaling



\## 📁 Project Structure

production-webapp-terraform/

├── main.tf # Root configuration

├── variables.tf # Variable definitions

├── outputs.tf # Output definitions

├── modules/ # Reusable modules

│ ├── vpc/ # VPC module

│ ├── alb/ # Load balancer module

│ └── autoscaling/ # Auto scaling module

├── scripts/ # Helper scripts

├── docs/ # Documentation

├── examples/ # Example configurations

└── templates/ # Template files



text



\## 👩‍💻 Author

\*\*Aishwarya Rachakonda\*\*

\- Date: February 13, 2026

\- Email: rachakonda.aishwarya@company.com



\## 📝 License

Copyright © 2026 Aishwarya Rachakonda. All rights reserved.

