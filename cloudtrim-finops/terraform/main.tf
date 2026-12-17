terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  type        = string
  description = "AWS region where CloudTrim FinOps runs"
  default     = "us-east-1"
}

variable "name_prefix" {
  type        = string
  description = "Prefix applied to AWS resources"
  default     = "cloudtrim-finops"
}

variable "container_image" {
  type        = string
  description = "AWS Marketplace ECR image URI for CloudTrim FinOps"
  default     = "709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/cloudtrim-finops:1.0.0"
}

variable "marketplace_product_code" {
  type        = string
  description = "AWS Marketplace Product Code"
  default     = "dqvzg4crnxxcwguffdm0qu29z"
}

variable "marketplace_mode" {
  type        = string
  description = "AWS Marketplace metering mode (enabled, dry_run, disabled)"
  default     = "enabled"
}

variable "scan_mode" {
  type        = string
  description = "Scanner mode (aws or demo)"
  default     = "aws"
}

variable "scan_regions" {
  type        = string
  description = "Comma-separated AWS regions to audit"
  default     = "us-east-1"
}

variable "scan_interval_minutes" {
  type        = number
  description = "Background scan interval in minutes (0 disables scheduled scans)"
  default     = 360
}

variable "admin_api_key" {
  type        = string
  description = "Secret X-Admin-Key for /api/* and /dashboard endpoints (min 12 chars)"
  sensitive   = true
}

variable "slack_webhook_url" {
  type        = string
  description = "Optional Slack incoming webhook URL"
  default     = ""
  sensitive   = true
}

variable "sns_topic_arn" {
  type        = string
  description = "Optional Amazon SNS Topic ARN for savings alerts"
  default     = ""
}

variable "vpc_id" {
  type        = string
  description = "Target VPC ID"
}

variable "subnet_ids" {
  type        = list(string)
  description = "At least two subnet IDs for the ALB and ECS Fargate tasks"
}

variable "allowed_ingress_cidr" {
  type        = string
  description = "CIDR block allowed to reach port 80 on the ALB"
  default     = "10.0.0.0/8"
}

resource "aws_cloudwatch_log_group" "cloudtrim" {
  name              = "/ecs/${var.name_prefix}"
  retention_in_days = 30
}

data "aws_iam_policy_document" "ecs_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "task_execution" {
  name               = "${var.name_prefix}-exec-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json
}

resource "aws_iam_role_policy_attachment" "task_execution" {
  role       = aws_iam_role.task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role" "task" {
  name               = "${var.name_prefix}-task-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json
}

data "aws_iam_policy_document" "task_permissions" {
  statement {
    effect = "Allow"
    actions = [
      "ec2:DescribeVolumes",
      "ec2:DescribeAddresses",
      "ec2:DescribeSnapshots",
      "ec2:DescribeInstances",
      "rds:DescribeDBInstances",
      "cloudwatch:GetMetricStatistics",
      "s3:ListAllMyBuckets",
      "s3:GetLifecycleConfiguration",
    ]
    resources = ["*"]
  }

  statement {
    effect = "Allow"
    actions = [
      "aws-marketplace:RegisterUsage",
      "aws-marketplace:MeterUsage",
    ]
    resources = ["*"]
  }

  statement {
    effect    = "Allow"
    actions   = ["sns:Publish"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "task" {
  name   = "${var.name_prefix}-readonly-finops"
  role   = aws_iam_role.task.id
  policy = data.aws_iam_policy_document.task_permissions.json
}

resource "aws_security_group" "alb" {
  name        = "${var.name_prefix}-alb-sg"
  description = "Allow HTTP inbound to CloudTrim FinOps ALB"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ingress_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "task" {
  name        = "${var.name_prefix}-task-sg"
  description = "Allow traffic from ALB to CloudTrim FinOps ECS tasks"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_lb" "cloudtrim" {
  name               = substr(replace(var.name_prefix, "_", "-"), 0, 32)
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.subnet_ids
}

resource "aws_lb_target_group" "cloudtrim" {
  name        = substr("${replace(var.name_prefix, "_", "-")}-tg", 0, 32)
  port        = 8080
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.vpc_id

  health_check {
    path                = "/health"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.cloudtrim.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.cloudtrim.arn
  }
}

resource "aws_ecs_cluster" "cloudtrim" {
  name = "${var.name_prefix}-cluster"
}

resource "aws_ecs_task_definition" "cloudtrim" {
  family                   = "${var.name_prefix}-task"
  cpu                      = "512"
  memory                   = "1024"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  execution_role_arn       = aws_iam_role.task_execution.arn
  task_role_arn            = aws_iam_role.task.arn

  container_definitions = jsonencode([
    {
      name      = "cloudtrim"
      image     = var.container_image
      essential = true
      portMappings = [
        {
          containerPort = 8080
          hostPort      = 8080
          protocol      = "tcp"
        }
      ]
      environment = [
        { name = "CLOUDTRIM_SCAN_MODE", value = var.scan_mode },
        { name = "CLOUDTRIM_AWS_REGIONS", value = var.scan_regions },
        { name = "CLOUDTRIM_SCAN_INTERVAL_MINUTES", value = tostring(var.scan_interval_minutes) },
        { name = "CLOUDTRIM_ADMIN_API_KEY", value = var.admin_api_key },
        { name = "CLOUDTRIM_SLACK_WEBHOOK_URL", value = var.slack_webhook_url },
        { name = "CLOUDTRIM_SNS_TOPIC_ARN", value = var.sns_topic_arn },
        { name = "CLOUDTRIM_MARKETPLACE_MODE", value = var.marketplace_mode },
        { name = "CLOUDTRIM_MARKETPLACE_PRODUCT_CODE", value = var.marketplace_product_code },
        { name = "CLOUDTRIM_MARKETPLACE_REGION", value = var.aws_region },
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.cloudtrim.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "cloudtrim"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "cloudtrim" {
  name            = "${var.name_prefix}-service"
  cluster         = aws_ecs_cluster.cloudtrim.id
  task_definition = aws_ecs_task_definition.cloudtrim.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    assign_public_ip = true
    subnets          = var.subnet_ids
    security_groups  = [aws_security_group.task.id]
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.cloudtrim.arn
    container_name   = "cloudtrim"
    container_port   = 8080
  }

  depends_on = [aws_lb_listener.http]
}

output "dashboard_url" {
  description = "CloudTrim FinOps Web Dashboard URL"
  value       = "http://${aws_lb.cloudtrim.dns_name}/dashboard"
}
