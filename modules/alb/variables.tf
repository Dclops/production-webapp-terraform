# ============================================
# ALB MODULE - VARIABLES
# ============================================
# Project: Production Web Application Infrastructure
# Author: Aishwarya Rachakonda
# Date: February 13, 2026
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
  description = "ID of the VPC where ALB will be deployed"
  type        = string
  
  validation {
    condition     = can(regex("^vpc-", var.vpc_id))
    error_message = "VPC ID must start with 'vpc-'."
  }
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs for ALB deployment"
  type        = list(string)
  
  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "At least 2 public subnets are required for high availability."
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
# OPTIONAL VARIABLES WITH DEFAULTS
# ============================================

variable "alb_scheme" {
  description = "Scheme of the load balancer (internet-facing or internal)"
  type        = string
  default     = "internet-facing"
  
  validation {
    condition     = contains(["internet-facing", "internal"], var.alb_scheme)
    error_message = "ALB scheme must be either 'internet-facing' or 'internal'."
  }
}

variable "alb_type" {
  description = "Type of load balancer"
  type        = string
  default     = "application"
  
  validation {
    condition     = var.alb_type == "application"
    error_message = "ALB type must be 'application'."
  }
}

variable "enable_deletion_protection" {
  description = "Enable deletion protection for ALB"
  type        = bool
  default     = true
}

variable "enable_cross_zone_load_balancing" {
  description = "Enable cross-zone load balancing"
  type        = bool
  default     = true
}

variable "enable_http2" {
  description = "Enable HTTP/2 support"
  type        = bool
  default     = true
}

variable "idle_timeout" {
  description = "Idle timeout in seconds"
  type        = number
  default     = 60
  
  validation {
    condition     = var.idle_timeout >= 1 && var.idle_timeout <= 4000
    error_message = "Idle timeout must be between 1 and 4000 seconds."
  }
}

variable "target_group_port" {
  description = "Port for target group"
  type        = number
  default     = 80
  
  validation {
    condition     = contains([80, 443, 8080, 8443], var.target_group_port)
    error_message = "Target group port must be 80, 443, 8080, or 8443."
  }
}

variable "target_group_protocol" {
  description = "Protocol for target group"
  type        = string
  default     = "HTTP"
  
  validation {
    condition     = contains(["HTTP", "HTTPS"], var.target_group_protocol)
    error_message = "Target group protocol must be HTTP or HTTPS."
  }
}

variable "health_check_path" {
  description = "Path for health check endpoint"
  type        = string
  default     = "/health"
  
  validation {
    condition     = can(regex("^/", var.health_check_path))
    error_message = "Health check path must start with '/'."
  }
}

variable "health_check_interval" {
  description = "Interval for health checks in seconds"
  type        = number
  default     = 30
  
  validation {
    condition     = var.health_check_interval >= 5 && var.health_check_interval <= 300
    error_message = "Health check interval must be between 5 and 300 seconds."
  }
}

variable "health_check_timeout" {
  description = "Timeout for health checks in seconds"
  type        = number
  default     = 5
  
  validation {
    condition     = var.health_check_timeout >= 2 && var.health_check_timeout <= 60
    error_message = "Health check timeout must be between 2 and 60 seconds."
  }
}

variable "healthy_threshold" {
  description = "Number of consecutive health check successes before marking healthy"
  type        = number
  default     = 3
  
  validation {
    condition     = var.healthy_threshold >= 2 && var.healthy_threshold <= 10
    error_message = "Healthy threshold must be between 2 and 10."
  }
}

variable "unhealthy_threshold" {
  description = "Number of consecutive health check failures before marking unhealthy"
  type        = number
  default     = 3
  
  validation {
    condition     = var.unhealthy_threshold >= 2 && var.unhealthy_threshold <= 10
    error_message = "Unhealthy threshold must be between 2 and 10."
  }
}

variable "enable_http_listener" {
  description = "Enable HTTP listener on port 80"
  type        = bool
  default     = true
}

variable "enable_https_listener" {
  description = "Enable HTTPS listener on port 443"
  type        = bool
  default     = true
}

variable "certificate_domain" {
  description = "Domain name for SSL certificate"
  type        = string
  default     = "example.com"
}

variable "access_logs_enabled" {
  description = "Enable access logs for ALB"
  type        = bool
  default     = false
}

variable "access_logs_s3_bucket" {
  description = "S3 bucket name for access logs"
  type        = string
  default     = null
}

variable "access_logs_s3_prefix" {
  description = "S3 prefix for access logs"
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}