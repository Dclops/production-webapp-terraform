# ============================================
# PRODUCTION WEB APP - VARIABLES
# ============================================
# Project: Production Web Application Infrastructure
# Author: Aishwarya Rachakonda
# Date: February 13, 2026
# Description: Centralized variable definitions with validation
# ============================================

# ============================================
# PROJECT CONFIGURATION
# ============================================

variable "project_name" {
  description = "Name of the project - used for resource naming and tagging"
  type        = string
  default     = "prod-webapp"
  
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "Project name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "environment" {
  description = "Deployment environment (production, staging, development)"
  type        = string
  default     = "production"
  
  validation {
    condition     = contains(["production", "staging", "development"], var.environment)
    error_message = "Environment must be production, staging, or development."
  }
}

variable "region" {
  description = "AWS region for resource deployment"
  type        = string
  default     = "us-east-1"
  
  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]{1}$", var.region))
    error_message = "Region must be a valid AWS region format (e.g., us-east-1)."
  }
}

# ============================================
# VPC CONFIGURATION
# ============================================

variable "vpc_cidr" {
  description = "CIDR block for the VPC network"
  type        = string
  default     = "10.0.0.0/16"
  
  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "VPC CIDR must be a valid IPv4 CIDR block."
  }
}

variable "availability_zones" {
  description = "List of AWS Availability Zones for multi-AZ deployment"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
  
  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "At least 2 availability zones are required for high availability."
  }
}

variable "public_subnets" {
  description = "CIDR blocks for public subnets (internet-facing)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  
  validation {
    condition     = length(var.public_subnets) == length(var.availability_zones)
    error_message = "Number of public subnets must match number of availability zones."
  }
}

variable "private_subnets" {
  description = "CIDR blocks for private subnets (internal only)"
  type        = list(string)
  default     = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
  
  validation {
    condition     = length(var.private_subnets) == length(var.availability_zones)
    error_message = "Number of private subnets must match number of availability zones."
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

variable "key_name" {
  description = "SSH key pair name for EC2 instance access"
  type        = string
  default     = "webapp-key"
}

# ============================================
# OUTPUT CONFIGURATION
# ============================================

variable "output_dir" {
  description = "Directory path for generated infrastructure files"
  type        = string
  default     = "./outputs"
  
  validation {
    condition     = can(regex("^\\.?/?[a-zA-Z0-9_/-]+$", var.output_dir))
    error_message = "Output directory must be a valid filesystem path."
  }
}