# ============================================
# AUTO SCALING MODULE - VARIABLES
# ============================================
# Project: Production Web Application Infrastructure
# Author: Aishwarya Rachakonda
# Date: February 13, 2026
# ============================================

# ============================================
# REQUIRED VARIABLES
# ============================================

variable "project_name" {
  description = "Name of the project for resource naming and tagging"
  type        = string
  
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "Project name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "environment" {
  description = "Deployment environment (production, staging, development)"
  type        = string
  
  validation {
    condition     = contains(["production", "staging", "development"], var.environment)
    error_message = "Environment must be production, staging, or development."
  }
}

variable "vpc_id" {
  description = "ID of the VPC where instances will be deployed"
  type        = string
  
  validation {
    condition     = can(regex("^vpc-", var.vpc_id))
    error_message = "VPC ID must start with 'vpc-'."
  }
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for instance deployment"
  type        = list(string)
  
  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "At least 2 private subnets are required for high availability."
  }
}

variable "alb_security_group_id" {
  description = "ID of the ALB security group for ingress rules"
  type        = string
  
  validation {
    condition     = can(regex("^sg-", var.alb_security_group_id))
    error_message = "Security group ID must start with 'sg-'."
  }
}

variable "target_group_arns" {
  description = "List of target group ARNs for Auto Scaling Group registration"
  type        = list(string)
  
  validation {
    condition     = length(var.target_group_arns) >= 1
    error_message = "At least one target group ARN is required."
  }
}

variable "region" {
  description = "AWS region where resources will be deployed"
  type        = string
  
  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]{1}$", var.region))
    error_message = "Region must be a valid AWS region format (e.g., us-east-1)."
  }
}

variable "output_dir" {
  description = "Directory path for generated infrastructure files"
  type        = string
  
  validation {
    condition     = can(regex("^\\.?/?[a-zA-Z0-9_/-]+$", var.output_dir))
    error_message = "Output directory must be a valid filesystem path."
  }
}

# ============================================
# AUTO SCALING CONFIGURATION
# ============================================

variable "instance_type" {
  description = "EC2 instance type for web servers"
  type        = string
  default     = "t3.micro"
  
  validation {
    condition     = can(regex("^[a-z][0-9]?[a-z]+\\.?[a-z]*$", var.instance_type))
    error_message = "Instance type must be a valid EC2 instance type (e.g., t3.micro)."
  }
}

variable "key_name" {
  description = "SSH key pair name for EC2 instance access"
  type        = string
  default     = "webapp-key"
}

variable "min_size" {
  description = "Minimum number of instances in Auto Scaling Group"
  type        = number
  default     = 2
  
  validation {
    condition     = var.min_size >= 2
    error_message = "Minimum size must be at least 2 for high availability."
  }
}

variable "max_size" {
  description = "Maximum number of instances in Auto Scaling Group"
  type        = number
  default     = 10
  
  validation {
    condition     = var.max_size >= var.min_size
    error_message = "Maximum size must be greater than or equal to minimum size."
  }
}

variable "desired_capacity" {
  description = "Desired number of instances in Auto Scaling Group"
  type        = number
  default     = 2
  
  validation {
    condition     = var.desired_capacity >= var.min_size && var.desired_capacity <= var.max_size
    error_message = "Desired capacity must be between min_size and max_size."
  }
}

# ============================================
# LAUNCH TEMPLATE CONFIGURATION
# ============================================

variable "ami_id" {
  description = "AMI ID for EC2 instances"
  type        = string
  default     = "ami-0c55b159cbfafe1f0"  # Amazon Linux 2
  
  validation {
    condition     = can(regex("^ami-", var.ami_id))
    error_message = "AMI ID must start with 'ami-'."
  }
}

variable "root_volume_size" {
  description = "Size of root EBS volume in GB"
  type        = number
  default     = 20
  
  validation {
    condition     = var.root_volume_size >= 8 && var.root_volume_size <= 100
    error_message = "Root volume size must be between 8 and 100 GB."
  }
}

variable "root_volume_type" {
  description = "Type of root EBS volume"
  type        = string
  default     = "gp3"
  
  validation {
    condition     = contains(["gp2", "gp3", "io1", "io2", "st1", "sc1"], var.root_volume_type)
    error_message = "Volume type must be gp2, gp3, io1, io2, st1, or sc1."
  }
}

variable "encrypt_volumes" {
  description = "Enable EBS volume encryption"
  type        = bool
  default     = true
}

variable "http_tokens" {
  description = "Metadata token requirement (required = IMDSv2)"
  type        = string
  default     = "required"
  
  validation {
    condition     = contains(["optional", "required"], var.http_tokens)
    error_message = "http_tokens must be 'optional' or 'required'."
  }
}

# ============================================
# SCALING POLICY CONFIGURATION
# ============================================

variable "scale_up_threshold" {
  description = "CPU threshold for scale up (%)"
  type        = number
  default     = 80
  
  validation {
    condition     = var.scale_up_threshold >= 50 && var.scale_up_threshold <= 90
    error_message = "Scale up threshold must be between 50 and 90 percent."
  }
}

variable "scale_down_threshold" {
  description = "CPU threshold for scale down (%)"
  type        = number
  default     = 30
  
  validation {
    condition     = var.scale_down_threshold >= 20 && var.scale_down_threshold <= 50
    error_message = "Scale down threshold must be between 20 and 50 percent."
  }
}

variable "target_cpu_utilization" {
  description = "Target CPU utilization for tracking policy"
  type        = number
  default     = 70
  
  validation {
    condition     = var.target_cpu_utilization >= 50 && var.target_cpu_utilization <= 90
    error_message = "Target CPU utilization must be between 50 and 90 percent."
  }
}

variable "evaluation_periods" {
  description = "Number of evaluation periods for CloudWatch alarms"
  type        = number
  default     = 2
  
  validation {
    condition     = var.evaluation_periods >= 1 && var.evaluation_periods <= 10
    error_message = "Evaluation periods must be between 1 and 10."
  }
}

variable "period" {
  description = "Period for CloudWatch alarms in seconds"
  type        = number
  default     = 120
  
  validation {
    condition     = var.period >= 60 && var.period <= 300
    error_message = "Period must be between 60 and 300 seconds."
  }
}

# ============================================
# HEALTH CHECK CONFIGURATION
# ============================================

variable "health_check_grace_period" {
  description = "Grace period for health checks in seconds"
  type        = number
  default     = 300
  
  validation {
    condition     = var.health_check_grace_period >= 0 && var.health_check_grace_period <= 3600
    error_message = "Health check grace period must be between 0 and 3600 seconds."
  }
}

variable "health_check_type" {
  description = "Type of health check (ELB or EC2)"
  type        = string
  default     = "ELB"
  
  validation {
    condition     = contains(["ELB", "EC2"], var.health_check_type)
    error_message = "Health check type must be 'ELB' or 'EC2'."
  }
}

# ============================================
# USER DATA CONFIGURATION
# ============================================

variable "user_data_script" {
  description = "Path to user data script file"
  type        = string
  default     = "user-data.sh"
}

# ============================================
# MONITORING CONFIGURATION
# ============================================

variable "enable_detailed_monitoring" {
  description = "Enable detailed CloudWatch monitoring"
  type        = bool
  default     = true
}

variable "enable_cloudwatch_agent" {
  description = "Install and configure CloudWatch agent"
  type        = bool
  default     = true
}

# ============================================
# SCHEDULED ACTIONS CONFIGURATION
# ============================================

variable "enable_scheduled_actions" {
  description = "Enable scheduled scaling actions"
  type        = bool
  default     = false
}

variable "business_hours_start" {
  description = "Start time for business hours scaling (cron format)"
  type        = string
  default     = "0 9 * * MON-FRI"
}

variable "business_hours_end" {
  description = "End time for business hours scaling (cron format)"
  type        = string
  default     = "0 17 * * MON-FRI"
}

# ============================================
# LIFE CYCLE HOOKS CONFIGURATION
# ============================================

variable "enable_lifecycle_hooks" {
  description = "Enable lifecycle hooks"
  type        = bool
  default     = false
}

# ============================================
# TAGS
# ============================================

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}