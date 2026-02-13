# ============================================
# AUTO SCALING MODULE - EC2 INSTANCE MANAGEMENT
# ============================================
# Project: Production Web Application Infrastructure
# Author: Aishwarya Rachakonda
# Date: February 13, 2026
# Description: Creates simulated Auto Scaling Group with launch templates and scaling policies
# ============================================

# ============================================
# RANDOM IDS FOR RESOURCE NAMING
# ============================================
resource "random_id" "sg" {
  byte_length = 8
}

resource "random_id" "lt" {
  byte_length = 8
}

resource "random_id" "asg" {
  byte_length = 8
}

resource "random_id" "asp_up" {
  byte_length = 8
}

resource "random_id" "asp_down" {
  byte_length = 8
}

# ============================================
# INSTANCE SECURITY GROUP
# ============================================
resource "local_file" "security_group" {
  filename = "${var.output_dir}/instance-security-group.json"
  
  content = jsonencode({
    id          = "sg-${random_id.sg.hex}"
    name        = "${var.project_name}-${var.environment}-instance-sg"
    description = "Security group for EC2 instances in Auto Scaling Group"
    vpc_id      = var.vpc_id
    
    ingress_rules = [
      {
        description     = "HTTP traffic from ALB"
        from_port       = 80
        to_port         = 80
        protocol        = "tcp"
        security_groups = [var.alb_security_group_id]
      },
      {
        description     = "SSH access from bastion host (restricted)"
        from_port       = 22
        to_port         = 22
        protocol        = "tcp"
        cidr_blocks     = ["10.0.0.0/16"]  # VPC CIDR
      },
      {
        description     = "HTTPS traffic from ALB"
        from_port       = 443
        to_port         = 443
        protocol        = "tcp"
        security_groups = [var.alb_security_group_id]
      }
    ]
    
    egress_rules = [
      {
        description     = "Outbound internet access"
        from_port       = 0
        to_port         = 0
        protocol        = "-1"
        cidr_blocks     = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
      }
    ]
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-instance-sg"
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
# IAM ROLE FOR EC2 INSTANCES (Simulated)
# ============================================
resource "local_file" "iam_role" {
  filename = "${var.output_dir}/iam-role.json"
  
  content = jsonencode({
    role_arn = "arn:aws:iam::123456789012:role/${var.project_name}-${var.environment}-ec2-role"
    role_name = "${var.project_name}-${var.environment}-ec2-role"
    
    assume_role_policy = {
      Version = "2012-10-17"
      Statement = [
        {
          Effect = "Allow"
          Principal = {
            Service = "ec2.amazonaws.com"
          }
          Action = "sts:AssumeRole"
        }
      ]
    }
    
    policies = [
      {
        name = "AmazonSSMManagedInstanceCore"
        arn  = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
      },
      {
        name = "CloudWatchAgentServerPolicy"
        arn  = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
      }
    ]
    
    instance_profile_arn = "arn:aws:iam::123456789012:instance-profile/${var.project_name}-${var.environment}-ec2-profile"
    instance_profile_name = "${var.project_name}-${var.environment}-ec2-profile"
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-ec2-role"
      Environment = var.environment
    }
  })
  
  file_permission = "0644"
}

# ============================================
# LAUNCH TEMPLATE
# ============================================
resource "local_file" "launch_template" {
  filename = "${var.output_dir}/launch-template.json"
  
  content = jsonencode({
    id          = "lt-${random_id.lt.hex}"
    name        = "${var.project_name}-${var.environment}-lt"
    description = "Launch template for production web application"
    
    image_id      = "ami-0c55b159cbfafe1f0"  # Amazon Linux 2
    instance_type = var.instance_type
    key_name      = var.key_name
    
    network_interfaces = [
      {
        associate_public_ip_address = false
        security_groups            = [jsondecode(local_file.security_group.content).id]
        delete_on_termination      = true
      }
    ]
    
    iam_instance_profile = {
      arn = jsondecode(local_file.iam_role.content).instance_profile_arn
      name = jsondecode(local_file.iam_role.content).instance_profile_name
    }
    
    user_data = base64encode(local_file.user_data.content)
    
    block_device_mappings = [
      {
        device_name = "/dev/xvda"
        ebs = {
          volume_size           = 20
          volume_type           = "gp3"
          delete_on_termination = true
          encrypted            = true
          throughput           = 125
          iops                 = 3000
        }
      },
      {
        device_name = "/dev/xvdf"
        ebs = {
          volume_size           = 50
          volume_type           = "gp3"
          delete_on_termination = true
          encrypted            = true
        }
      }
    ]
    
    metadata_options = {
      http_endpoint               = "enabled"
      http_tokens                = "required"
      http_put_response_hop_limit = 1
    }
    
    monitoring = {
      enabled = true
    }
    
    tag_specifications = [
      {
        resource_type = "instance"
        tags = {
          Name        = "${var.project_name}-${var.environment}-instance"
          Environment = var.environment
          Project     = var.project_name
          ManagedBy   = "Terraform"
        }
      },
      {
        resource_type = "volume"
        tags = {
          Name        = "${var.project_name}-${var.environment}-volume"
          Environment = var.environment
          Backup      = "true"
        }
      }
    ]
    
    tags = {
      Name        = "${var.project_name}-${var.environment}-lt"
      Environment = var.environment
    }
  })
  
  depends_on = [
    local_file.security_group,
    local_file.iam_role,
    local_file.user_data
  ]
  file_permission = "0644"
}

# ============================================
# AUTO SCALING GROUP
# ============================================
resource "local_file" "auto_scaling_group" {
  filename = "${var.output_dir}/auto-scaling-group.json"
  
  content = jsonencode({
    id        = "asg-${random_id.asg.hex}"
    arn       = "arn:aws:autoscaling:${var.region}:123456789012:autoScalingGroup:${random_id.asg.hex}:autoScalingGroupName/${var.project_name}-${var.environment}-asg"
    name      = "${var.project_name}-${var.environment}-asg"
    
    vpc_zone_identifier = var.private_subnet_ids
    target_group_arns   = var.target_group_arns
    
    launch_template = {
      id      = jsondecode(local_file.launch_template.content).id
      version = "$Latest"
    }
    
    min_size         = var.min_size
    max_size         = var.max_size
    desired_capacity = var.desired_capacity
    
    health_check_type         = "ELB"
    health_check_grace_period = 300
    
    default_cooldown          = 300
    termination_policies     = ["Default"]
    
    enabled_metrics = [
      "GroupMinSize",
      "GroupMaxSize",
      "GroupDesiredCapacity",
      "GroupInServiceInstances",
      "GroupPendingInstances",
      "GroupStandbyInstances",
      "GroupTerminatingInstances",
      "GroupTotalInstances"
    ]
    
    metrics_granularity = "1Minute"
    
    tags = [
      {
        key                 = "Name"
        value               = "${var.project_name}-${var.environment}-asg-instance"
        propagate_at_launch = true
      },
      {
        key                 = "Environment"
        value               = var.environment
        propagate_at_launch = true
      },
      {
        key                 = "Project"
        value               = var.project_name
        propagate_at_launch = true
      },
      {
        key                 = "ManagedBy"
        value               = "Terraform"
        propagate_at_launch = true
      }
    ]
  })
  
  depends_on = [local_file.launch_template]
  file_permission = "0644"
}

# ============================================
# AUTO SCALING POLICIES
# ============================================
resource "local_file" "scaling_policies" {
  filename = "${var.output_dir}/scaling-policies.json"
  
  content = jsonencode({
    scale_up_policy = {
      arn                   = "arn:aws:autoscaling:${var.region}:123456789012:scalingPolicy:${random_id.asp_up.hex}:autoScalingGroupName/${var.project_name}-${var.environment}-asg:policyName/${var.project_name}-scale-up"
      name                  = "${var.project_name}-scale-up"
      scaling_adjustment    = 1
      adjustment_type       = "ChangeInCapacity"
      cooldown             = 300
      autoscaling_group_name = jsondecode(local_file.auto_scaling_group.content).name
    }
    
    scale_down_policy = {
      arn                   = "arn:aws:autoscaling:${var.region}:123456789012:scalingPolicy:${random_id.asp_down.hex}:autoScalingGroupName/${var.project_name}-${var.environment}-asg:policyName/${var.project_name}-scale-down"
      name                  = "${var.project_name}-scale-down"
      scaling_adjustment    = -1
      adjustment_type       = "ChangeInCapacity"
      cooldown             = 300
      autoscaling_group_name = jsondecode(local_file.auto_scaling_group.content).name
    }
    
    target_tracking_policy = {
      arn                   = "arn:aws:autoscaling:${var.region}:123456789012:scalingPolicy:${random_id.asp_up.hex}-tracking:autoScalingGroupName/${var.project_name}-${var.environment}-asg:policyName/${var.project_name}-cpu-tracking"
      name                  = "${var.project_name}-cpu-tracking"
      policy_type          = "TargetTrackingScaling"
      autoscaling_group_name = jsondecode(local_file.auto_scaling_group.content).name
      
      target_tracking_configuration = {
        predefined_metric_specification = {
          predefined_metric_type = "ASGAverageCPUUtilization"
        }
        target_value = 70.0
        disable_scale_in = false
      }
    }
  })
  
  depends_on = [local_file.auto_scaling_group]
  file_permission = "0644"
}

# ============================================
# CLOUDWATCH ALARMS
# ============================================
resource "local_file" "cloudwatch_alarms" {
  filename = "${var.output_dir}/cloudwatch-alarms.json"
  
  content = jsonencode({
    high_cpu_alarm = {
      alarm_name          = "${var.project_name}-${var.environment}-high-cpu"
      alarm_description   = "Scale up if CPU > 80% for 2 consecutive periods"
      
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 2
      metric_name        = "CPUUtilization"
      namespace          = "AWS/EC2"
      period             = 120
      statistic          = "Average"
      threshold          = 80
      treat_missing_data = "notBreaching"
      
      dimensions = {
        AutoScalingGroupName = jsondecode(local_file.auto_scaling_group.content).name
      }
      
      alarm_actions = [jsondecode(local_file.scaling_policies.content).scale_up_policy.arn]
      ok_actions    = [jsondecode(local_file.scaling_policies.content).scale_down_policy.arn]
      
      alarm_actions_enabled = true
    }
    
    low_cpu_alarm = {
      alarm_name          = "${var.project_name}-${var.environment}-low-cpu"
      alarm_description   = "Scale down if CPU < 30% for 2 consecutive periods"
      
      comparison_operator = "LessThanThreshold"
      evaluation_periods  = 2
      metric_name        = "CPUUtilization"
      namespace          = "AWS/EC2"
      period             = 120
      statistic          = "Average"
      threshold          = 30
      treat_missing_data = "notBreaching"
      
      dimensions = {
        AutoScalingGroupName = jsondecode(local_file.auto_scaling_group.content).name
      }
      
      alarm_actions = [jsondecode(local_file.scaling_policies.content).scale_down_policy.arn]
      
      alarm_actions_enabled = true
    }
    
    high_memory_alarm = {
      alarm_name          = "${var.project_name}-${var.environment}-high-memory"
      alarm_description   = "Alert if memory usage > 90%"
      
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 2
      metric_name        = "mem_used_percent"
      namespace          = "CWAgent"
      period             = 300
      statistic          = "Average"
      threshold          = 90
      
      dimensions = {
        AutoScalingGroupName = jsondecode(local_file.auto_scaling_group.content).name
      }
      
      alarm_actions = []
      insufficient_data_actions = []
    }
    
    high_disk_alarm = {
      alarm_name          = "${var.project_name}-${var.environment}-high-disk"
      alarm_description   = "Alert if disk usage > 85%"
      
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 2
      metric_name        = "disk_used_percent"
      namespace          = "CWAgent"
      period             = 300
      statistic          = "Average"
      threshold          = 85
      
      dimensions = {
        AutoScalingGroupName = jsondecode(local_file.auto_scaling_group.content).name
      }
    }
  })
  
  depends_on = [
    local_file.auto_scaling_group,
    local_file.scaling_policies
  ]
  file_permission = "0644"
}

# ============================================
# SCHEDULED ACTIONS (Optional)
# ============================================
resource "local_file" "scheduled_actions" {
  filename = "${var.output_dir}/scheduled-actions.json"
  
  content = jsonencode({
    business_hours_scale_up = {
      arn                    = "arn:aws:autoscaling:${var.region}:123456789012:scheduledAction:${random_id.asg.hex}-business-up"
      scheduled_action_name = "${var.project_name}-business-hours-up"
      autoscaling_group_name = jsondecode(local_file.auto_scaling_group.content).name
      
      min_size         = var.min_size
      max_size         = var.max_size
      desired_capacity = var.desired_capacity + 2
      
      recurrence      = "0 9 * * MON-FRI"
      start_time      = timeadd(timestamp(), "24h")
      time_zone      = "America/New_York"
    }
    
    business_hours_scale_down = {
      arn                    = "arn:aws:autoscaling:${var.region}:123456789012:scheduledAction:${random_id.asg.hex}-business-down"
      scheduled_action_name = "${var.project_name}-business-hours-down"
      autoscaling_group_name = jsondecode(local_file.auto_scaling_group.content).name
      
      min_size         = var.min_size
      max_size         = var.max_size
      desired_capacity = var.desired_capacity
      
      recurrence      = "0 17 * * MON-FRI"
      start_time      = timeadd(timestamp(), "24h")
      time_zone      = "America/New_York"
    }
  })
  
  depends_on = [local_file.auto_scaling_group]
  file_permission = "0644"
}

# ============================================
# LIFE CYCLE HOOKS (Optional)
# ============================================
resource "local_file" "lifecycle_hooks" {
  filename = "${var.output_dir}/lifecycle-hooks.json"
  
  content = jsonencode({
    launch_hook = {
      name                    = "${var.project_name}-launch-hook"
      autoscaling_group_name  = jsondecode(local_file.auto_scaling_group.content).name
      lifecycle_transition    = "autoscaling:EC2_INSTANCE_LAUNCHING"
      notification_target_arn = "arn:aws:sns:${var.region}:123456789012:${var.project_name}-lifecycle"
      role_arn               = "arn:aws:iam::123456789012:role/aws-service-role/autoscaling.amazonaws.com/AWSServiceRoleForAutoScaling"
      heartbeat_timeout      = 300
      default_result        = "CONTINUE"
    }
    
    terminate_hook = {
      name                    = "${var.project_name}-terminate-hook"
      autoscaling_group_name  = jsondecode(local_file.auto_scaling_group.content).name
      lifecycle_transition    = "autoscaling:EC2_INSTANCE_TERMINATING"
      notification_target_arn = "arn:aws:sns:${var.region}:123456789012:${var.project_name}-lifecycle"
      role_arn               = "arn:aws:iam::123456789012:role/aws-service-role/autoscaling.amazonaws.com/AWSServiceRoleForAutoScaling"
      heartbeat_timeout      = 300
      default_result        = "CONTINUE"
    }
  })
  
  depends_on = [local_file.auto_scaling_group]
  file_permission = "0644"
}