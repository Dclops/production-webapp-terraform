# ============================================
# ALB MODULE - OUTPUTS
# ============================================
# Project: Production Web Application Infrastructure
# Author: Aishwarya Rachakonda
# Date: February 13, 2026
# Description: Outputs for ALB module to be used by other modules
# ============================================

# ============================================
# LOAD BALANCER INFORMATION
# ============================================

output "alb_id" {
  description = "ID of the Application Load Balancer"
  value       = jsondecode(local_file.alb.content).id
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = jsondecode(local_file.alb.content).arn
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = jsondecode(local_file.alb.content).dns_name
}

output "alb_name" {
  description = "Name of the Application Load Balancer"
  value       = jsondecode(local_file.alb.content).name
}

output "alb_canonical_hosted_zone_id" {
  description = "Canonical hosted zone ID of the ALB"
  value       = jsondecode(local_file.alb.content).canonical_hosted_zone_id
}

output "alb_scheme" {
  description = "Scheme of the load balancer"
  value       = jsondecode(local_file.alb.content).scheme
}

output "alb_type" {
  description = "Type of load balancer"
  value       = jsondecode(local_file.alb.content).type
}

output "alb_security_group_id" {
  description = "ID of the ALB security group"
  value       = jsondecode(local_file.alb_security_group.content).id
}

output "alb_security_group_name" {
  description = "Name of the ALB security group"
  value       = jsondecode(local_file.alb_security_group.content).name
}

output "alb_subnet_ids" {
  description = "List of subnet IDs where ALB is deployed"
  value       = jsondecode(local_file.alb.content).subnets
}

# ============================================
# TARGET GROUP INFORMATION
# ============================================

output "target_group_arn" {
  description = "ARN of the target group"
  value       = jsondecode(local_file.target_group.content).arn
}

output "target_group_name" {
  description = "Name of the target group"
  value       = jsondecode(local_file.target_group.content).name
}

output "target_group_port" {
  description = "Port of the target group"
  value       = jsondecode(local_file.target_group.content).port
}

output "target_group_protocol" {
  description = "Protocol of the target group"
  value       = jsondecode(local_file.target_group.content).protocol
}

output "target_group_vpc_id" {
  description = "VPC ID of the target group"
  value       = jsondecode(local_file.target_group.content).vpc_id
}

output "target_group_health_check" {
  description = "Health check configuration of the target group"
  value       = jsondecode(local_file.target_group.content).health_check
}

output "target_group_health_check_path" {
  description = "Health check path of the target group"
  value       = jsondecode(local_file.target_group.content).health_check.path
}

# ============================================
# LISTENER INFORMATION
# ============================================

output "http_listener_arn" {
  description = "ARN of the HTTP listener"
  value       = jsondecode(local_file.listener_http.content).arn
}

output "http_listener_port" {
  description = "Port of the HTTP listener"
  value       = jsondecode(local_file.listener_http.content).port
}

output "http_listener_protocol" {
  description = "Protocol of the HTTP listener"
  value       = jsondecode(local_file.listener_http.content).protocol
}

output "https_listener_arn" {
  description = "ARN of the HTTPS listener"
  value       = jsondecode(local_file.listener_https.content).arn
}

output "https_listener_port" {
  description = "Port of the HTTPS listener"
  value       = jsondecode(local_file.listener_https.content).port
}

output "https_listener_protocol" {
  description = "Protocol of the HTTPS listener"
  value       = jsondecode(local_file.listener_https.content).protocol
}

output "https_listener_ssl_policy" {
  description = "SSL policy of the HTTPS listener"
  value       = jsondecode(local_file.listener_https.content).ssl_policy
}

output "certificate_arn" {
  description = "ARN of the SSL certificate"
  value       = jsondecode(local_file.ssl_certificate.content).arn
}

output "certificate_domain" {
  description = "Domain name of the SSL certificate"
  value       = jsondecode(local_file.ssl_certificate.content).domain_name
}

# ============================================
# LISTENER RULES
# ============================================

output "api_rule_arn" {
  description = "ARN of the API path-based routing rule"
  value       = jsondecode(local_file.listener_rules.content).api_rule.arn
}

output "health_check_rule_arn" {
  description = "ARN of the health check routing rule"
  value       = jsondecode(local_file.listener_rules.content).health_check_rule.arn
}

# ============================================
# COMPREHENSIVE OUTPUTS
# ============================================

output "alb_all" {
  description = "Complete ALB configuration as a single object"
  value = {
    load_balancer = jsondecode(local_file.alb.content)
    security_group = jsondecode(local_file.alb_security_group.content)
    target_group   = jsondecode(local_file.target_group.content)
    listeners = {
      http  = jsondecode(local_file.listener_http.content)
      https = jsondecode(local_file.listener_https.content)
    }
    rules = jsondecode(local_file.listener_rules.content)
    certificate = jsondecode(local_file.ssl_certificate.content)
  }
}

# ============================================
# URLS AND ENDPOINTS
# ============================================

output "alb_url" {
  description = "Full URL of the load balancer"
  value       = "http://${jsondecode(local_file.alb.content).dns_name}"
}

output "alb_https_url" {
  description = "HTTPS URL of the load balancer"
  value       = "https://${jsondecode(local_file.alb.content).dns_name}"
}

output "health_check_url" {
  description = "Health check endpoint URL"
  value       = "http://${jsondecode(local_file.alb.content).dns_name}/health"
}

output "api_endpoint" {
  description = "API endpoint URL"
  value       = "http://${jsondecode(local_file.alb.content).dns_name}/api"
}

# ============================================
# METRICS AND MONITORING
# ============================================

output "alb_metrics_namespace" {
  description = "CloudWatch namespace for ALB metrics"
  value       = jsondecode(local_file.alb_metrics.content).namespace
}

output "alb_metrics_dimensions" {
  description = "CloudWatch dimensions for ALB metrics"
  value       = jsondecode(local_file.alb_metrics.content).dimensions
}

# ============================================
# LOAD BALANCER SUMMARY
# ============================================

output "alb_summary" {
  description = "Human-readable ALB summary"
  value = <<-EOT
╔══════════════════════════════════════════════════════════════════╗
║                    LOAD BALANCER SUMMARY                         ║
╠══════════════════════════════════════════════════════════════════╣
║                                                                  ║
║  ALB Name:     ${jsondecode(local_file.alb.content).name}        ║
║  DNS Name:     ${jsondecode(local_file.alb.content).dns_name}    ║
║  Scheme:       ${jsondecode(local_file.alb.content).scheme}      ║
║  Type:         ${jsondecode(local_file.alb.content).type}        ║
║                                                                  ║
║  Listeners:                                                     ║
║    - HTTP:80  ${jsondecode(local_file.listener_http.content).arn} ║
║    - HTTPS:443 ${jsondecode(local_file.listener_https.content).arn} ║
║                                                                  ║
║  Target Group: ${jsondecode(local_file.target_group.content).name} ║
║  Health Check: ${jsondecode(local_file.target_group.content).health_check.path} ║
║                                                                  ║
║  Web Application: http://${jsondecode(local_file.alb.content).dns_name} ║
║  Health Check:   http://${jsondecode(local_file.alb.content).dns_name}/health ║
║                                                                  ║
╚══════════════════════════════════════════════════════════════════╝
EOT
}