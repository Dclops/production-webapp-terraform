# ============================================
# VPC MODULE - NETWORK INFRASTRUCTURE
# ============================================
# Project: Production Web Application Infrastructure
# Author: Aishwarya Rachakonda
# Date: February 13, 2026
# Description: Creates simulated VPC with public/private subnets across 3 AZs
# ============================================

# ============================================
# RANDOM IDS FOR RESOURCE NAMING
# ============================================
resource "random_id" "vpc" {
  byte_length = 8
}

resource "random_id" "igw" {
  byte_length = 8
}

resource "random_id" "nat" {
  byte_length = 8
}

resource "random_id" "eip" {
  byte_length = 8
}

resource "random_id" "rtb_public" {
  byte_length = 8
}

resource "random_id" "rtb_private" {
  byte_length = 8
}

# ============================================
# VPC (Virtual Private Cloud)
# ============================================
resource "local_file" "vpc" {
  filename = "${var.output_dir}/vpc.json"
  
  content = jsonencode({
    id         = "vpc-${random_id.vpc.hex}"
    cidr_block = var.vpc_cidr
    region     = var.region
    enable_dns_hostnames = true
    enable_dns_support   = true
    instance_tenancy     = "default"
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-vpc"
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
      CreatedBy   = "Aishwarya Rachakonda"
      CreatedAt   = timestamp()
      AZs         = join(",", var.availability_zones)
    }
  })
  
  file_permission = "0644"
}

# ============================================
# INTERNET GATEWAY
# ============================================
resource "local_file" "internet_gateway" {
  filename = "${var.output_dir}/internet-gateway.json"
  
  content = jsonencode({
    id    = "igw-${random_id.igw.hex}"
    vpc_id = jsondecode(local_file.vpc.content).id
    tags = {
      Name        = "${var.project_name}-${var.environment}-igw"
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
    }
  })
  
  depends_on = [local_file.vpc]
  file_permission = "0644"
}

# ============================================
# ELASTIC IP for NAT Gateway
# ============================================
resource "local_file" "elastic_ip" {
  filename = "${var.output_dir}/elastic-ip.json"
  
  content = jsonencode({
    id         = "eipalloc-${random_id.eip.hex}"
    public_ip  = "54.${random_id.eip.hex[0:2]}.${random_id.eip.hex[2:4]}.${random_id.eip.hex[4:6]}"
    domain     = "vpc"
    tags = {
      Name        = "${var.project_name}-${var.environment}-eip"
      Environment = var.environment
      Project     = var.project_name
    }
  })
  
  file_permission = "0644"
}

# ============================================
# PUBLIC SUBNETS (Internet-facing)
# ============================================
resource "local_file" "public_subnets" {
  count = length(var.public_subnets)
  
  filename = "${var.output_dir}/public-subnet-${count.index}.json"
  
  content = jsonencode({
    id               = "subnet-public-${count.index}"
    vpc_id           = jsondecode(local_file.vpc.content).id
    cidr_block       = var.public_subnets[count.index]
    availability_zone = var.availability_zones[count.index]
    type             = "public"
    map_public_ip    = true
    available_ip_count = 251
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-public-${count.index}"
      Environment = var.environment
      Project     = var.project_name
      Type        = "Public"
      AZ          = var.availability_zones[count.index]
      Tier        = "web"
    }
  })
  
  depends_on = [local_file.vpc]
  file_permission = "0644"
}

# ============================================
# PRIVATE SUBNETS (Internal only)
# ============================================
resource "local_file" "private_subnets" {
  count = length(var.private_subnets)
  
  filename = "${var.output_dir}/private-subnet-${count.index}.json"
  
  content = jsonencode({
    id               = "subnet-private-${count.index}"
    vpc_id           = jsondecode(local_file.vpc.content).id
    cidr_block       = var.private_subnets[count.index]
    availability_zone = var.availability_zones[count.index]
    type             = "private"
    map_public_ip    = false
    available_ip_count = 251
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-private-${count.index}"
      Environment = var.environment
      Project     = var.project_name
      Type        = "Private"
      AZ          = var.availability_zones[count.index]
      Tier        = "application"
    }
  })
  
  depends_on = [local_file.vpc]
  file_permission = "0644"
}

# ============================================
# NAT GATEWAY
# ============================================
resource "local_file" "nat_gateway" {
  filename = "${var.output_dir}/nat-gateway.json"
  
  content = jsonencode({
    id           = "nat-${random_id.nat.hex}"
    subnet_id    = jsondecode(local_file.public_subnets[0].content).id
    allocation_id = jsondecode(local_file.elastic_ip.content).id
    public_ip    = jsondecode(local_file.elastic_ip.content).public_ip
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-nat"
      Environment = var.environment
      Project     = var.project_name
    }
  })
  
  depends_on = [
    local_file.public_subnets, 
    local_file.elastic_ip
  ]
  file_permission = "0644"
}

# ============================================
# PUBLIC ROUTE TABLE
# ============================================
resource "local_file" "public_route_table" {
  filename = "${var.output_dir}/public-route-table.json"
  
  content = jsonencode({
    id        = "rtb-public-${random_id.rtb_public.hex}"
    vpc_id    = jsondecode(local_file.vpc.content).id
    
    routes = [
      {
        destination_cidr_block = var.vpc_cidr
        target                = "local"
        origin               = "CreateRouteTable"
        state                = "active"
      },
      {
        destination_cidr_block = "0.0.0.0/0"
        gateway_id            = jsondecode(local_file.internet_gateway.content).id
        origin               = "CreateRoute"
        state                = "active"
      }
    ]
    
    associations = [
      for idx, subnet in local_file.public_subnets : {
        subnet_id      = jsondecode(subnet.content).id
        route_table_id = "rtb-public-${random_id.rtb_public.hex}"
        main           = false
      }
    ]
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-public-rt"
      Environment = var.environment
      Project     = var.project_name
      Type        = "Public"
    }
  })
  
  depends_on = [
    local_file.vpc,
    local_file.internet_gateway,
    local_file.public_subnets
  ]
  file_permission = "0644"
}

# ============================================
# PRIVATE ROUTE TABLE
# ============================================
resource "local_file" "private_route_table" {
  filename = "${var.output_dir}/private-route-table.json"
  
  content = jsonencode({
    id        = "rtb-private-${random_id.rtb_private.hex}"
    vpc_id    = jsondecode(local_file.vpc.content).id
    
    routes = [
      {
        destination_cidr_block = var.vpc_cidr
        target                = "local"
        origin               = "CreateRouteTable"
        state                = "active"
      },
      {
        destination_cidr_block = "0.0.0.0/0"
        nat_gateway_id        = jsondecode(local_file.nat_gateway.content).id
        origin               = "CreateRoute"
        state                = "active"
      }
    ]
    
    associations = [
      for idx, subnet in local_file.private_subnets : {
        subnet_id      = jsondecode(subnet.content).id
        route_table_id = "rtb-private-${random_id.rtb_private.hex}"
        main           = false
      }
    ]
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-private-rt"
      Environment = var.environment
      Project     = var.project_name
      Type        = "Private"
    }
  })
  
  depends_on = [
    local_file.vpc,
    local_file.nat_gateway,
    local_file.private_subnets
  ]
  file_permission = "0644"
}

# ============================================
# NETWORK ACLs (Simulated)
# ============================================
resource "local_file" "network_acls" {
  filename = "${var.output_dir}/network-acls.json"
  
  content = jsonencode({
    default_nacl = {
      id     = "acl-${random_id.vpc.hex}"
      vpc_id = jsondecode(local_file.vpc.content).id
      
      ingress_rules = [
        {
          rule_number = 100
          protocol    = "-1"
          rule_action = "allow"
          cidr_block  = "0.0.0.0/0"
          from_port   = 0
          to_port     = 0
        }
      ]
      
      egress_rules = [
        {
          rule_number = 100
          protocol    = "-1"
          rule_action = "allow"
          cidr_block  = "0.0.0.0/0"
          from_port   = 0
          to_port     = 0
        }
      ]
    }
  })
  
  depends_on = [local_file.vpc]
  file_permission = "0644"
}

# ============================================
# VPC FLOW LOGS (Simulated)
# ============================================
resource "local_file" "flow_logs" {
  filename = "${var.output_dir}/flow-logs.json"
  
  content = jsonencode({
    id                   = "fl-${random_id.vpc.hex}"
    vpc_id              = jsondecode(local_file.vpc.content).id
    traffic_type        = "ALL"
    max_aggregation_interval = 600
    
    destination_options = {
      file_format                = "plain-text"
      hive_compatible_partitions = false
      per_hour_partition        = true
    }
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-flow-logs"
      Environment = var.environment
    }
  })
  
  depends_on = [local_file.vpc]
  file_permission = "0644"
}

# ============================================
# VPC ENDPOINTS for S3 (Simulated)
# ============================================
resource "local_file" "vpc_endpoints" {
  filename = "${var.output_dir}/vpc-endpoints.json"
  
  content = jsonencode({
    s3_endpoint = {
      id             = "vpce-${random_id.vpc.hex}"
      vpc_id         = jsondecode(local_file.vpc.content).id
      service_name   = "com.amazonaws.${var.region}.s3"
      vpc_endpoint_type = "Gateway"
      
      route_table_ids = [
        "rtb-private-${random_id.rtb_private.hex}",
        "rtb-public-${random_id.rtb_public.hex}"
      ]
      
      tags = {
        Name = "${var.project_name}-${var.environment}-s3-endpoint"
      }
    }
  })
  
  depends_on = [
    local_file.vpc,
    local_file.private_route_table,
    local_file.public_route_table
  ]
  file_permission = "0644"
}

# ============================================
# DHCP OPTIONS SET
# ============================================
resource "local_file" "dhcp_options" {
  filename = "${var.output_dir}/dhcp-options.json"
  
  content = jsonencode({
    id                    = "dopt-${random_id.vpc.hex}"
    domain_name          = "${var.region}.compute.internal"
    domain_name_servers  = ["AmazonProvidedDNS"]
    ntp_servers          = ["169.254.169.123"]
    
    tags = {
      Name = "${var.project_name}-${var.environment}-dhcp-options"
    }
  })
  
  file_permission = "0644"
}