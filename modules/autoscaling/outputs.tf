# ============================================
# AUTO SCALING MODULE - OUTPUTS
# ============================================
# Project: Production Web Application Infrastructure
# Author: Aishwarya Rachakonda
# Date: February 13, 2026
# Description: Outputs for Auto Scaling module to be used by root module
# ============================================

# ============================================
# AUTO SCALING GROUP INFORMATION
# ============================================

output "asg_id" {
  description = "ID of the Auto Scaling Group"
  value       = jsondecode(local_file.auto_scaling_group.content).id
}

output "asg_arn" {
  description = "ARN of the Auto Scaling Group"
  value       = jsondecode(local_file.auto_scaling_group.content).arn
}

output "asg_name" {
  description = "Name of the Auto Scaling Group"
  value       = jsondecode(local_file.auto_scaling_group.content).name
}

output "asg_min_size" {
  description = "Minimum size of the Auto Scaling Group"
  value       = jsondecode(local_file.auto_scaling_group.content).min_size
}

output "asg_max_size" {
  description = "Maximum size of the Auto Scaling Group"
  value       = jsondecode(local_file.auto_scaling_group.content).max_size
}

output "asg_desired_capacity" {
  description = "Desired capacity of the Auto Scaling Group"
  value       = jsondecode(local_file.auto_scaling_group.content).desired_capacity
}

output "asg_health_check_type" {
  description = "Health check type of the Auto Scaling Group"
  value       = jsondecode(local_file.auto_scaling_group.content).health_check_type
}

output "asg_vpc_zone_identifier" {
  description = "List of subnet IDs where instances are deployed"
  value       = jsondecode(local_file.auto_scaling_group.content).vpc_zone_identifier
}

output "asg_target_group_arns" {
  description = "List of target group ARNs attached to the ASG"
  value       = jsondecode(local_file.auto_scaling_group.content).target_group_arns
}

# ============================================
# LAUNCH TEMPLATE INFORMATION
# ============================================

output "launch_template_id" {
  description = "ID of the launch template"
  value       = jsondecode(local_file.launch_template.content).id
}

output "launch_template_name" {
  description = "Name of the launch template"
  value       = jsondecode(local_file.launch_template.content).name
}

output "launch_template_instance_type" {
  description = "Instance type defined in the launch template"
  value       = jsondecode(local_file.launch_template.content).instance_type
}

output "launch_template_ami" {
  description = "AMI ID defined in the launch template"
  value       = jsondecode(local_file.launch_template.content).image_id
}

output "launch_template_user_data" {
  description = "Base64 encoded user data script"
  value       = jsondecode(local_file.launch_template.content).user_data
  sensitive   = true
}

# ============================================
# SECURITY GROUP INFORMATION
# ============================================

output "security_group_id" {
  description = "ID of the instance security group"
  value       = jsondecode(local_file.security_group.content).id
}

output "security_group_name" {
  description = "Name of the instance security group"
  value       = jsondecode(local_file.security_group.content).name
}

output "security_group_ingress_rules" {
  description = "Ingress rules of the security group"
  value       = jsondecode(local_file.security_group.content).ingress_rules
}

output "security_group_egress_rules" {
  description = "Egress rules of the security group"
  value       = jsondecode(local_file.security_group.content).egress_rules
}

# ============================================
# IAM INFORMATION
# ============================================

output "iam_role_arn" {
  description = "ARN of the IAM role for EC2 instances"
  value       = jsondecode(local_file.iam_role.content).role_arn
}

output "iam_role_name" {
  description = "Name of the IAM role for EC2 instances"
  value       = jsondecode(local_file.iam_role.content).role_name
}

output "instance_profile_arn" {
  description = "ARN of the instance profile"
  value       = jsondecode(local_file.iam_role.content).instance_profile_arn
}

output "instance_profile_name" {
  description = "Name of the instance profile"
  value       = jsondecode(local_file.iam_role.content).instance_profile_name
}

# ============================================
# SCALING POLICY INFORMATION
# ============================================

output "scale_up_policy_arn" {
  description = "ARN of the scale up policy"
  value       = jsondecode(local_file.scaling_policies.content).scale_up_policy.arn
}

output "scale_up_policy_name" {
  description = "Name of the scale up policy"
  value       = jsondecode(local_file.scaling_policies.content).scale_up_policy.name
}

output "scale_down_policy_arn" {
  description = "ARN of the scale down policy"
  value       = jsondecode(local_file.scaling_policies.content).scale_down_policy.arn
}

output "scale_down_policy_name" {
  description = "Name of the scale down policy"
  value       = jsondecode(local_file.scaling_policies.content).scale_down_policy.name
}

output "target_tracking_policy_arn" {
  description = "ARN of the target tracking policy"
  value       = jsondecode(local_file.scaling_policies.content).target_tracking_policy.arn
}

output "target_tracking_policy_name" {
  description = "Name of the target tracking policy"
  value       = jsondecode(local_file.scaling_policies.content).target_tracking_policy.name
}

output "target_cpu_utilization" {
  description = "Target CPU utilization for scaling"
  value       = jsondecode(local_file.scaling_policies.content).target_tracking_policy.target_tracking_configuration.target_value
}

# ============================================
# CLOUDWATCH ALARM INFORMATION
# ============================================

output "high_cpu_alarm_name" {
  description = "Name of the high CPU alarm"
  value       = jsondecode(local_file.cloudwatch_alarms.content).high_cpu_alarm.alarm_name
}

output "high_cpu_alarm_arn" {
  description = "ARN of the high CPU alarm"
  value       = "${jsondecode(local_file.cloudwatch_alarms.content).high_cpu_alarm.alarm_name}-arn"
}

output "low_cpu_alarm_name" {
  description = "Name of the low CPU alarm"
  value       = jsondecode(local_file.cloudwatch_alarms.content).low_cpu_alarm.alarm_name
}

output "low_cpu_alarm_arn" {
  description = "ARN of the low CPU alarm"
  value       = "${jsondecode(local_file.cloudwatch_alarms.content).low_cpu_alarm.alarm_name}-arn"
}

output "high_cpu_threshold" {
  description = "Threshold for high CPU alarm"
  value       = jsondecode(local_file.cloudwatch_alarms.content).high_cpu_alarm.threshold
}

output "low_cpu_threshold" {
  description = "Threshold for low CPU alarm"
  value       = jsondecode(local_file.cloudwatch_alarms.content).low_cpu_alarm.threshold
}

# ============================================
# SCHEDULED ACTION INFORMATION
# ============================================

output "scheduled_actions" {
  description = "Scheduled scaling actions (if enabled)"
  value       = try(jsondecode(local_file.scheduled_actions.content), null)
}

# ============================================
# LIFE CYCLE HOOK INFORMATION
# ============================================

output "lifecycle_hooks" {
  description = "Lifecycle hooks (if enabled)"
  value       = try(jsondecode(local_file.lifecycle_hooks.content), null)
}

# ============================================
# COMPREHENSIVE OUTPUTS
# ============================================

output "autoscaling_all" {
  description = "Complete Auto Scaling configuration as a single object"
  value = {
    auto_scaling_group = jsondecode(local_file.auto_scaling_group.content)
    launch_template    = jsondecode(local_file.launch_template.content)
    security_group     = jsondecode(local_file.security_group.content)
    iam               = jsondecode(local_file.iam_role.content)
    scaling_policies  = jsondecode(local_file.scaling_policies.content)
    cloudwatch_alarms = jsondecode(local_file.cloudwatch_alarms.content)
  }
}

# ============================================
# AUTO SCALING SUMMARY
# ============================================

output "autoscaling_summary" {
  description = "Human-readable Auto Scaling summary"
  value = <<-EOT
╔══════════════════════════════════════════════════════════════════╗
║                    AUTO SCALING SUMMARY                          ║
╠══════════════════════════════════════════════════════════════════╣
║                                                                  ║
║  Auto Scaling Group: ${jsondecode(local_file.auto_scaling_group.content).name} ║
║  Launch Template:   ${jsondecode(local_file.launch_template.content).name}    ║
║  Instance Type:     ${jsondecode(local_file.launch_template.content).instance_type} ║
║                                                                  ║
║  Capacity:                                                     ║
║    - Min: ${jsondecode(local_file.auto_scaling_group.content).min_size}              ║
║    - Desired: ${jsondecode(local_file.auto_scaling_group.content).desired_capacity}        ║
║    - Max: ${jsondecode(local_file.auto_scaling_group.content).max_size}              ║
║                                                                  ║
║  Scaling Policies:                                             ║
║    - Scale Up:   CPU > ${jsondecode(local_file.cloudwatch_alarms.content).high_cpu_alarm.threshold}% ║
║    - Scale Down: CPU < ${jsondecode(local_file.cloudwatch_alarms.content).low_cpu_alarm.threshold}%  ║
║    - Target Tracking: ${jsondecode(local_file.scaling_policies.content).target_tracking_policy.target_tracking_configuration.target_value}% CPU ║
║                                                                  ║
║  Security Group: ${jsondecode(local_file.security_group.content).id} ║
║  IAM Role:       ${jsondecode(local_file.iam_role.content).role_name} ║
║                                                                  ║
╚══════════════════════════════════════════════════════════════════╝
EOT
}

# ============================================
# INSTANCE INFORMATION
# ============================================

output "instance_count" {
  description = "Current instance count (simulated)"
  value = {
    min      = jsondecode(local_file.auto_scaling_group.content).min_size
    desired  = jsondecode(local_file.auto_scaling_group.content).desired_capacity
    max      = jsondecode(local_file.auto_scaling_group.content).max_size
  }
}

output "instance_details" {
  description = "Details about the EC2 instances"
  value = {
    ami_id        = jsondecode(local_file.launch_template.content).image_id
    instance_type = jsondecode(local_file.launch_template.content).instance_type
    key_name      = jsondecode(local_file.launch_template.content).key_name
    root_volume   = jsondecode(local_file.launch_template.content).block_device_mappings[0].ebs
    data_volume   = jsondecode(local_file.launch_template.content).block_device_mappings[1].ebs
  }
}

# ============================================
# MONITORING INFORMATION
# ============================================

output "monitoring_info" {
  description = "Monitoring configuration details"
  value = {
    detailed_monitoring = jsondecode(local_file.launch_template.content).monitoring.enabled
    cloudwatch_alarms   = [
      jsondecode(local_file.cloudwatch_alarms.content).high_cpu_alarm.alarm_name,
      jsondecode(local_file.cloudwatch_alarms.content).low_cpu_alarm.alarm_name
    ]
    metrics_enabled     = jsondecode(local_file.auto_scaling_group.content).enabled_metrics
  }
}