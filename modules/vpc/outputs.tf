# ============================================
# VPC MODULE - OUTPUTS
# ============================================
# Project: Production Web Application Infrastructure
# Author: Aishwarya Rachakonda
# Date: February 13, 2026
# Description: Outputs for VPC module to be used by other modules
# ============================================

# ============================================
# VPC INFORMATION
# ============================================

output "vpc_id" {
  description = "ID of the VPC"
  value       = jsondecode(local_file.vpc.content).id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = jsondecode(local_file.vpc.content).cidr_block
}

output "vpc_arn" {
  description = "ARN of the VPC"
  value       = "arn:aws:ec2:${var.region}:123456789012:vpc/${jsondecode(local_file.vpc.content).id}"
}

output "vpc_main_route_table_id" {
  description = "ID of the main route table"
  value       = "rtb-main-${random_id.vpc.hex}"
}

output "vpc_owner_id" {
  description = "ID of the VPC owner"
  value       = "123456789012"
}

# ============================================
# SUBNET INFORMATION
# ============================================

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = [for s in local_file.public_subnets : jsondecode(s.content).id]
}

output "public_subnet_cidrs" {
  description = "List of public subnet CIDR blocks"
  value       = [for s in local_file.public_subnets : jsondecode(s.content).cidr_block]
}

output "public_subnet_azs" {
  description = "List of availability zones for public subnets"
  value       = [for s in local_file.public_subnets : jsondecode(s.content).availability_zone]
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = [for s in local_file.private_subnets : jsondecode(s.content).id]
}

output "private_subnet_cidrs" {
  description = "List of private subnet CIDR blocks"
  value       = [for s in local_file.private_subnets : jsondecode(s.content).cidr_block]
}

output "private_subnet_azs" {
  description = "List of availability zones for private subnets"
  value       = [for s in local_file.private_subnets : jsondecode(s.content).availability_zone]
}

output "public_subnet_count" {
  description = "Number of public subnets"
  value       = length(local_file.public_subnets)
}

output "private_subnet_count" {
  description = "Number of private subnets"
  value       = length(local_file.private_subnets)
}

# ============================================
# GATEWAY INFORMATION
# ============================================

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = jsondecode(local_file.internet_gateway.content).id
}

output "internet_gateway_arn" {
  description = "ARN of the Internet Gateway"
  value       = "arn:aws:ec2:${var.region}:123456789012:internet-gateway/${jsondecode(local_file.internet_gateway.content).id}"
}

output "nat_gateway_id" {
  description = "ID of the NAT Gateway"
  value       = jsondecode(local_file.nat_gateway.content).id
}

output "nat_gateway_public_ip" {
  description = "Public IP address of the NAT Gateway"
  value       = jsondecode(local_file.nat_gateway.content).public_ip
}

output "elastic_ip_id" {
  description = "ID of the Elastic IP"
  value       = jsondecode(local_file.elastic_ip.content).id
}

output "elastic_ip_address" {
  description = "Public IP address of the Elastic IP"
  value       = jsondecode(local_file.elastic_ip.content).public_ip
}

# ============================================
# ROUTE TABLE INFORMATION
# ============================================

output "public_route_table_id" {
  description = "ID of the public route table"
  value       = jsondecode(local_file.public_route_table.content).id
}

output "private_route_table_id" {
  description = "ID of the private route table"
  value       = jsondecode(local_file.private_route_table.content).id
}

output "public_route_table_routes" {
  description = "Routes in the public route table"
  value       = jsondecode(local_file.public_route_table.content).routes
}

output "private_route_table_routes" {
  description = "Routes in the private route table"
  value       = jsondecode(local_file.private_route_table.content).routes
}

# ============================================
# NETWORK ACL INFORMATION
# ============================================

output "default_network_acl_id" {
  description = "ID of the default network ACL"
  value       = jsondecode(local_file.network_acls.content).default_nacl.id
}

output "default_network_acl_rules" {
  description = "Rules of the default network ACL"
  value = {
    ingress = jsondecode(local_file.network_acls.content).default_nacl.ingress_rules
    egress  = jsondecode(local_file.network_acls.content).default_nacl.egress_rules
  }
}

# ============================================
# VPC ENDPOINT INFORMATION
# ============================================

output "s3_vpc_endpoint_id" {
  description = "ID of the S3 VPC endpoint"
  value       = jsondecode(local_file.vpc_endpoints.content).s3_endpoint.id
}

output "s3_vpc_endpoint_type" {
  description = "Type of the S3 VPC endpoint"
  value       = jsondecode(local_file.vpc_endpoints.content).s3_endpoint.vpc_endpoint_type
}

# ============================================
# DHCP OPTIONS INFORMATION
# ============================================

output "dhcp_options_id" {
  description = "ID of the DHCP options set"
  value       = jsondecode(local_file.dhcp_options.content).id
}

output "dhcp_options_domain_name" {
  description = "Domain name from DHCP options"
  value       = jsondecode(local_file.dhcp_options.content).domain_name
}

# ============================================
# FLOW LOGS INFORMATION
# ============================================

output "flow_logs_id" {
  description = "ID of the VPC Flow Logs"
  value       = jsondecode(local_file.flow_logs.content).id
}

output "flow_logs_traffic_type" {
  description = "Traffic type captured by flow logs"
  value       = jsondecode(local_file.flow_logs.content).traffic_type
}

# ============================================
# COMPREHENSIVE OUTPUTS
# ============================================

output "vpc_all" {
  description = "Complete VPC configuration as a single object"
  value = {
    vpc = {
      id         = jsondecode(local_file.vpc.content).id
      cidr       = jsondecode(local_file.vpc.content).cidr_block
      region     = jsondecode(local_file.vpc.content).region
      tags       = jsondecode(local_file.vpc.content).tags
    }
    
    subnets = {
      public  = [for s in local_file.public_subnets : jsondecode(s.content)]
      private = [for s in local_file.private_subnets : jsondecode(s.content)]
    }
    
    gateways = {
      internet_gateway = jsondecode(local_file.internet_gateway.content)
      nat_gateway      = jsondecode(local_file.nat_gateway.content)
      elastic_ip       = jsondecode(local_file.elastic_ip.content)
    }
    
    route_tables = {
      public  = jsondecode(local_file.public_route_table.content)
      private = jsondecode(local_file.private_route_table.content)
    }
    
    endpoints = {
      s3 = jsondecode(local_file.vpc_endpoints.content).s3_endpoint
    }
  }
}

# ============================================
# NETWORK SUMMARY
# ============================================

output "network_summary" {
  description = "Human-readable network summary"
  value = <<-EOT
╔══════════════════════════════════════════════════════════════════╗
║                        VPC NETWORK SUMMARY                       ║
╠══════════════════════════════════════════════════════════════════╣
║                                                                  ║
║  VPC ID:        ${jsondecode(local_file.vpc.content).id}         ║
║  CIDR Block:    ${jsondecode(local_file.vpc.content).cidr_block} ║
║  Region:        ${var.region}                                    ║
║                                                                  ║
║  Public Subnets:  ${length(local_file.public_subnets)} (3 AZs)   ║
║  Private Subnets: ${length(local_file.private_subnets)} (3 AZs)  ║
║                                                                  ║
║  Internet Gateway: ${jsondecode(local_file.internet_gateway.content).id} ║
║  NAT Gateway:      ${jsondecode(local_file.nat_gateway.content).id}      ║
║                                                                  ║
╚══════════════════════════════════════════════════════════════════╝
EOT
}