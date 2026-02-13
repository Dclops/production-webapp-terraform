# ============================================
# VPC MODULE - VARIABLES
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

variable "vpc_cidr" {
  description = "CIDR block for the VPC network"
  type        = string
  
  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "VPC CIDR must be a valid IPv4 CIDR block (e.g., 10.0.0.0/16)."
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

variable "availability_zones" {
  description = "List of AWS Availability Zones for multi-AZ deployment"
  type        = list(string)
  
  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "At least 2 availability zones are required for high availability."
  }
  
  validation {
    condition     = alltrue([for az in var.availability_zones : can(regex("^[a-z]{2}-[a-z]+-[0-9]{1}[a-z]$", az))])
    error_message = "Each availability zone must be a valid AWS AZ format (e.g., us-east-1a)."
  }
}

variable "public_subnets" {
  description = "List of CIDR blocks for public subnets (internet-facing)"
  type        = list(string)
  
  validation {
    condition     = length(var.public_subnets) == length(var.availability_zones)
    error_message = "Number of public subnets must match number of availability zones."
  }
  
  validation {
    condition     = alltrue([for cidr in var.public_subnets : can(cidrhost(cidr, 0))])
    error_message = "All public subnet CIDR blocks must be valid IPv4 CIDR blocks."
  }
}

variable "private_subnets" {
  description = "List of CIDR blocks for private subnets (internal only)"
  type        = list(string)
  
  validation {
    condition     = length(var.private_subnets) == length(var.availability_zones)
    error_message = "Number of private subnets must match number of availability zones."
  }
  
  validation {
    condition     = alltrue([for cidr in var.private_subnets : can(cidrhost(cidr, 0))])
    error_message = "All private subnet CIDR blocks must be valid IPv4 CIDR blocks."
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

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in VPC"
  type        = bool
  default     = true
}

variable "enable_dns_support" {
  description = "Enable DNS support in VPC"
  type        = bool
  default     = true
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnets"
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "Use a single NAT Gateway instead of one per AZ"
  type        = bool
  default     = true
}

variable "enable_vpn_gateway" {
  description = "Enable VPN Gateway"
  type        = bool
  default     = false
}

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs"
  type        = bool
  default     = true
}

variable "flow_logs_retention_days" {
  description = "Number of days to retain flow logs"
  type        = number
  default     = 30
  
  validation {
    condition     = var.flow_logs_retention_days >= 1 && var.flow_logs_retention_days <= 365
    error_message = "Flow logs retention days must be between 1 and 365."
  }
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}
