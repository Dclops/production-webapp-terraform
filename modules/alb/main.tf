# ============================================
# ALB MODULE - APPLICATION LOAD BALANCER
# ============================================
# Project: Production Web Application Infrastructure
# Author: Aishwarya Rachakonda
# Date: February 13, 2026
# Description: Creates simulated Application Load Balancer with listeners and target groups
# ============================================

# ============================================
# RANDOM IDS FOR RESOURCE NAMING
# ============================================
resource "random_id" "alb_sg" {
  byte_length = 8
}

resource "random_id" "alb" {
  byte_length = 8
}

resource "random_id" "alb_dns" {
  byte_length = 12
}

resource "random_id" "tg" {
  byte_length = 8
}

resource "random_id" "listener_http" {
  byte_length = 8
}

resource "random_id" "listener_https" {
  byte_length = 8
}

resource "random_id" "cert" {
  byte_length = 8
}

# ============================================
# ALB SECURITY GROUP
# ============================================
resource "local_file" "alb_security_group" {
  filename = "${var.output_dir}/alb-security-group.json"
  
  content = jsonencode({
    id          = "sg-${random_id.alb_sg.hex}"
    name        = "${var.project_name}-${var.environment}-alb-sg"
    description = "Security group for Application Load Balancer"
    vpc_id      = var.vpc_id
    
    ingress_rules = [
      {
        description     = "HTTP traffic from anywhere"
        from_port       = 80
        to_port         = 80
        protocol        = "tcp"
        cidr_blocks     = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
      },
      {
        description     = "HTTPS traffic from anywhere"
        from_port       = 443
        to_port         = 443
        protocol        = "tcp"
        cidr_blocks     = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
      }
    ]
    
    egress_rules = [
      {
        description     = "Outbound traffic to anywhere"
        from_port       = 0
        to_port         = 0
        protocol        = "-1"
        cidr_blocks     = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
      }
    ]
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-alb-sg"
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
      CreatedBy   = "Aishwarya Rachakonda"
      CreatedAt   = timestamp()
    }
  })
  
  file_permission = "0644"
}

# ============================================
# APPLICATION LOAD BALANCER
# ============================================
resource "local_file" "alb" {
  filename = "${var.output_dir}/alb.json"
  
  content = jsonencode({
    id         = "arn:aws:elasticloadbalancing:${var.region}:123456789012:loadbalancer/app/${var.project_name}-${var.environment}-alb/${random_id.alb.hex}"
    arn        = "arn:aws:elasticloadbalancing:${var.region}:123456789012:loadbalancer/app/${var.project_name}-${var.environment}-alb/${random_id.alb.hex}"
    name       = "${var.project_name}-${var.environment}-alb"
    dns_name   = "${var.project_name}-${var.environment}-alb-${random_id.alb_dns.hex}.${var.region}.elb.amazonaws.com"
    canonical_hosted_zone_id = "Z35SXDOTRQ7X7K"
    scheme     = "internet-facing"
    type       = "application"
    ip_address_type = "ipv4"
    
    security_groups = [jsondecode(local_file.alb_security_group.content).id]
    subnets         = var.public_subnet_ids
    
    enable_deletion_protection       = true
    enable_cross_zone_load_balancing = true
    enable_http2                     = true
    idle_timeout                     = 60
    
    attributes = {
      access_logs_s3_enabled = false
      access_logs_s3_bucket  = null
      access_logs_s3_prefix  = null
    }
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-alb"
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
    }
  })
  
  depends_on = [local_file.alb_security_group]
  file_permission = "0644"
}

# ============================================
# TARGET GROUP
# ============================================
resource "local_file" "target_group" {
  filename = "${var.output_dir}/target-group.json"
  
  content = jsonencode({
    arn         = "arn:aws:elasticloadbalancing:${var.region}:123456789012:targetgroup/${var.project_name}-${var.environment}-tg/${random_id.tg.hex}"
    name        = "${var.project_name}-${var.environment}-tg"
    port        = 80
    protocol    = "HTTP"
    protocol_version = "HTTP1"
    vpc_id      = var.vpc_id
    target_type = "instance"
    ip_address_type = "ipv4"
    
    health_check = {
      enabled             = true
      interval            = 30
      path                = "/health"
      port                = "traffic-port"
      protocol            = "HTTP"
      timeout             = 5
      healthy_threshold   = 3
      unhealthy_threshold = 3
      matcher             = "200-299"
    }
    
    stickiness = {
      enabled = false
      type    = "lb_cookie"
      cookie_duration = 86400
    }
    
    attributes = {
      deregistration_delay_timeout = 300
      slow_start_duration         = 0
      load_balancing_algorithm_type = "round_robin"
    }
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-tg"
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
    }
  })
  
  file_permission = "0644"
}

# ============================================
# HTTP LISTENER (PORT 80)
# ============================================
resource "local_file" "listener_http" {
  filename = "${var.output_dir}/listener-http.json"
  
  content = jsonencode({
    arn               = "arn:aws:elasticloadbalancing:${var.region}:123456789012:listener/app/${var.project_name}-${var.environment}-alb/${random_id.alb.hex}/${random_id.listener_http.hex}"
    load_balancer_arn = jsondecode(local_file.alb.content).arn
    port              = 80
    protocol          = "HTTP"
    
    default_action = {
      type             = "forward"
      target_group_arn = jsondecode(local_file.target_group.content).arn
      order            = 1
    }
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-http-listener"
      Environment = var.environment
    }
  })
  
  depends_on = [local_file.alb, local_file.target_group]
  file_permission = "0644"
}

# ============================================
# HTTPS LISTENER (PORT 443)
# ============================================
resource "local_file" "listener_https" {
  filename = "${var.output_dir}/listener-https.json"
  
  content = jsonencode({
    arn               = "arn:aws:elasticloadbalancing:${var.region}:123456789012:listener/app/${var.project_name}-${var.environment}-alb/${random_id.alb.hex}/${random_id.listener_https.hex}"
    load_balancer_arn = jsondecode(local_file.alb.content).arn
    port              = 443
    protocol          = "HTTPS"
    ssl_policy        = "ELBSecurityPolicy-2016-08"
    
    certificate_arn = "arn:aws:acm:${var.region}:123456789012:certificate/${random_id.cert.hex}-1234-5678-9012-123456789012"
    
    default_action = {
      type             = "forward"
      target_group_arn = jsondecode(local_file.target_group.content).arn
      order            = 1
    }
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-https-listener"
      Environment = var.environment
    }
  })
  
  depends_on = [local_file.alb, local_file.target_group]
  file_permission = "0644"
}

# ============================================
# LISTENER RULES (Path-based routing examples)
# ============================================
resource "local_file" "listener_rules" {
  filename = "${var.output_dir}/listener-rules.json"
  
  content = jsonencode({
    api_rule = {
      arn               = "arn:aws:elasticloadbalancing:${var.region}:123456789012:listener-rule/app/${var.project_name}-${var.environment}-alb/${random_id.alb.hex}/${random_id.listener_https.hex/${random_id.listener_http.hex}}"
      listener_arn      = jsondecode(local_file.listener_https.content).arn
      priority         = 10
      
      actions = [
        {
          type             = "forward"
          target_group_arn = jsondecode(local_file.target_group.content).arn
          order            = 1
        }
      ]
      
      conditions = [
        {
          field = "path-pattern"
          path_pattern = {
            values = ["/api/*", "/v1/*"]
          }
        }
      ]
    }
    
    health_check_rule = {
      arn               = "arn:aws:elasticloadbalancing:${var.region}:123456789012:listener-rule/app/${var.project_name}-${var.environment}-alb/${random_id.alb.hex}/${random_id.listener_http.hex}/${random_id.listener_http.hex}}"
      listener_arn      = jsondecode(local_file.listener_http.content).arn
      priority         = 20
      
      actions = [
        {
          type             = "forward"
          target_group_arn = jsondecode(local_file.target_group.content).arn
          order            = 1
        }
      ]
      
      conditions = [
        {
          field = "path-pattern"
          path_pattern = {
            values = ["/health", "/health/*"]
          }
        }
      ]
    }
  })
  
  depends_on = [
    local_file.listener_http,
    local_file.listener_https,
    local_file.target_group
  ]
  file_permission = "0644"
}

# ============================================
# LOAD BALANCER METRICS (Simulated CloudWatch)
# ============================================
resource "local_file" "alb_metrics" {
  filename = "${var.output_dir}/alb-metrics.json"
  
  content = jsonencode({
    namespace = "AWS/ApplicationELB"
    
    dimensions = {
      LoadBalancer = jsondecode(local_file.alb.content).name
      TargetGroup  = jsondecode(local_file.target_group.content).name
    }
    
    metrics = [
      {
        name        = "ActiveConnectionCount"
        statistic   = "Sum"
        unit        = "Count"
        description = "Total number of concurrent connections"
      },
      {
        name        = "RequestCount"
        statistic   = "Sum"
        unit        = "Count"
        description = "Number of requests processed"
      },
      {
        name        = "TargetResponseTime"
        statistic   = "Average"
        unit        = "Seconds"
        description = "Time until target responds"
      },
      {
        name        = "HTTPCode_Target_2XX_Count"
        statistic   = "Sum"
        unit        = "Count"
        description = "Success responses"
      },
      {
        name        = "HTTPCode_Target_4XX_Count"
        statistic   = "Sum"
        unit        = "Count"
        description = "Client error responses"
      },
      {
        name        = "HTTPCode_Target_5XX_Count"
        statistic   = "Sum"
        unit        = "Count"
        description = "Server error responses"
      }
    ]
  })
  
  depends_on = [local_file.alb, local_file.target_group]
  file_permission = "0644"
}

# ============================================
# SSL CERTIFICATE (Simulated ACM)
# ============================================
resource "local_file" "ssl_certificate" {
  filename = "${var.output_dir}/ssl-certificate.json"
  
  content = jsonencode({
    arn              = "arn:aws:acm:${var.region}:123456789012:certificate/${random_id.cert.hex}-1234-5678-9012-123456789012"
    domain_name      = "${var.project_name}-${var.environment}.example.com"
    status           = "ISSUED"
    type             = "AMAZON_ISSUED"
    renewal_eligibility = "ELIGIBLE"
    
    subject_alternative_names = [
      "www.${var.project_name}-${var.environment}.example.com",
      "api.${var.project_name}-${var.environment}.example.com"
    ]
    
    issued_at = timestamp()
    expires_at = timeadd(timestamp(), "8760h") # 1 year
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-cert"
      Environment = var.environment
    }
  })
  
  file_permission = "0644"
}