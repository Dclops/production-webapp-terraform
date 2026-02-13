# ============================================
# PRODUCTION WEB APP - OUTPUTS
# ============================================
# Project: Production Web Application Infrastructure
# Author: Aishwarya Rachakonda
# Date: February 13, 2026
# Description: Display infrastructure information after deployment
# ============================================

# ============================================
# PROJECT SUMMARY
# ============================================

output "project_summary" {
  description = "High-level project overview"
  value = <<-EOT
╔══════════════════════════════════════════════════════════════════╗
║                   PRODUCTION WEB APPLICATION                     ║
║                       INFRASTRUCTURE                             ║
╠══════════════════════════════════════════════════════════════════╣
║                                                                  ║
║  Project:        ${var.project_name}                             ║
║  Environment:    ${var.environment}                              ║
║  Region:         ${var.region}                                   ║
║  Status:         ✅ DEPLOYED SUCCESSFULLY                        ║
║  Generated:      ${timestamp()}                                  ║
║  Author:         Aishwarya Rachakonda                            ║
║                                                                  ║
║  VPC ID:         ${module.vpc.vpc_id}                            ║
║  ALB DNS:        ${module.alb.alb_dns_name}                      ║
║  ASG Name:       ${module.autoscaling.asg_name}                  ║
║                                                                  ║
║  Output Directory: ${var.output_dir}                             ║
║                                                                  ║
╚══════════════════════════════════════════════════════════════════╝
EOT
}

# ============================================
# ACCESS INFORMATION
# ============================================

output "access_urls" {
  description = "URLs for accessing the application and documentation"
  value = {
    web_application       = "http://${module.alb.alb_dns_name}"
    health_check         = "http://${module.alb.alb_dns_name}/health"
    infrastructure_report = "${var.output_dir}/infrastructure-report.md"
    deployment_summary    = "${var.output_dir}/deployment-summary.txt"
  }
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.alb.alb_dns_name
}

output "asg_name" {
  description = "Name of the Auto Scaling Group"
  value       = module.autoscaling.asg_name
}

output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

# ============================================
# NETWORK INFORMATION
# ============================================

output "network_info" {
  description = "Comprehensive network configuration details"
  value = {
    vpc_id             = module.vpc.vpc_id
    vpc_cidr           = var.vpc_cidr
    availability_zones = var.availability_zones
    public_subnets     = module.vpc.public_subnet_ids
    private_subnets    = module.vpc.private_subnet_ids
  }
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

# ============================================
# LOAD BALANCER INFORMATION
# ============================================

output "load_balancer_info" {
  description = "Comprehensive load balancer configuration details"
  value = {
    alb_dns_name     = module.alb.alb_dns_name
    security_group   = module.alb.alb_security_group_id
    target_group_arn = module.alb.target_group_arn
  }
}

# ============================================
# AUTO SCALING INFORMATION
# ============================================

output "auto_scaling_info" {
  description = "Comprehensive auto scaling configuration details"
  value = {
    asg_name         = module.autoscaling.asg_name
    instance_type    = var.instance_type
    min_size         = var.min_size
    max_size         = var.max_size
    desired_capacity = var.desired_capacity
    launch_template  = module.autoscaling.launch_template_id
    security_group   = module.autoscaling.security_group_id
  }
}

# ============================================
# DEPLOYMENT STATUS
# ============================================

output "deployment_complete" {
  description = "Deployment status confirmation"
  value       = "✅ Production web app infrastructure deployed successfully!"
}

output "next_steps" {
  description = "Recommended next actions"
  value = "Check the 'outputs' directory for generated files and reports. Run 'terraform show' to view complete state."
}

# ============================================
# TERRAFORM COMMANDS
# ============================================

output "terraform_commands" {
  description = "Useful Terraform commands for infrastructure management"
  value = <<-EOT
╔══════════════════════════════════════════════════════════════════╗
║                    TERRAFORM COMMAND REFERENCE                    ║
╠══════════════════════════════════════════════════════════════════╣
║                                                                  ║
║  🔍 View Current State:                                         ║
║     terraform show                                              ║
║     terraform state list                                        ║
║                                                                  ║
║  📝 Plan Changes:                                               ║
║     terraform plan                                              ║
║                                                                  ║
║  🚀 Apply Changes:                                              ║
║     terraform apply                                             ║
║                                                                  ║
║  🧹 Destroy Infrastructure:                                     ║
║     terraform destroy                                           ║
║                                                                  ║
║  📊 View Outputs:                                               ║
║     terraform output                                            ║
║     terraform output alb_dns_name                               ║
║                                                                  ║
║  📁 Generated Files:                                            ║
║     Get-ChildItem ${var.output_dir}                             ║
║                                                                  ║
╚══════════════════════════════════════════════════════════════════╝
EOT
}

# ============================================
# MODULE OUTPUTS (PASSTHROUGH)
# ============================================

output "vpc_module_outputs" {
  description = "All outputs from VPC module"
  value = {
    vpc_id             = module.vpc.vpc_id
    public_subnet_ids  = module.vpc.public_subnet_ids
    private_subnet_ids = module.vpc.private_subnet_ids
  }
}

output "alb_module_outputs" {
  description = "All outputs from ALB module"
  value = {
    alb_dns_name        = module.alb.alb_dns_name
    alb_security_group_id = module.alb.alb_security_group_id
    target_group_arn    = module.alb.target_group_arn
  }
}

output "autoscaling_module_outputs" {
  description = "All outputs from Auto Scaling module"
  value = {
    asg_name           = module.autoscaling.asg_name
    launch_template_id = module.autoscaling.launch_template_id
    security_group_id  = module.autoscaling.security_group_id
  }
}