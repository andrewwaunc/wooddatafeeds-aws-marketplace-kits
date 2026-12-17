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
  description = "AWS region to deploy AegisLLM Guard"
  default     = "us-east-1"
}

variable "name_prefix" {
  type        = string
  description = "Prefix applied to AWS resources"
  default     = "aegis-llm-guard"
}

variable "container_image" {
  type        = string
  description = "AWS Marketplace ECR image URI for AegisLLM Guard"
  default     = "709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/aegis-llm-guard:1.0.0"
}

variable "marketplace_product_code" {
  type        = string
  description = "AWS Marketplace Product Code"
  default     = "9yy3dafvks5wzmkx871nnyb94"
}

variable "marketplace_mode" {
  type        = string
  description = "AWS Marketplace metering mode (enabled, dry_run, disabled)"
  default     = "enabled"
}

variable "upstream_provider" {
  type        = string
  description = "LLM upstream provider (bedrock, openai, mock)"
  default     = "bedrock"
}

variable "admin_api_key" {
  type        = string
  description = "Secret X-Admin-Key for /admin/* and /dashboard endpoints (min 12 chars)"
  sensitive   = true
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

resource "aws_cloudwatch_log_group" "aegis" {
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
      "aws-marketplace:RegisterUsage",
      "aws-marketplace:MeterUsage",
    ]
    resources = ["*"]
  }

  statement {
    effect = "Allow"
    actions = [
      "bedrock:InvokeModel",
      "bedrock:InvokeModelWithResponseStream",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "task" {
  name   = "${var.name_prefix}-marketplace-bedrock"
  role   = aws_iam_role.task.id
  policy = data.aws_iam_policy_document.task_permissions.json
}

resource "aws_security_group" "alb" {
  name        = "${var.name_prefix}-alb-sg"
  description = "Allow HTTP inbound to AegisLLM Guard ALB"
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
  description = "Allow traffic from ALB to AegisLLM Guard ECS tasks"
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

resource "aws_lb" "aegis" {
  name               = substr(replace(var.name_prefix, "_", "-"), 0, 32)
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.subnet_ids
}

resource "aws_lb_target_group" "aegis" {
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
  load_balancer_arn = aws_lb.aegis.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.aegis.arn
  }
}

resource "aws_ecs_cluster" "aegis" {
  name = "${var.name_prefix}-cluster"
}

resource "aws_ecs_task_definition" "aegis" {
  family                   = "${var.name_prefix}-task"
  cpu                      = "512"
  memory                   = "1024"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  execution_role_arn       = aws_iam_role.task_execution.arn
  task_role_arn            = aws_iam_role.task.arn

  container_definitions = jsonencode([
    {
      name      = "aegis-guard"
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
        { name = "AEGIS_UPSTREAM_PROVIDER", value = var.upstream_provider },
        { name = "AEGIS_AWS_REGION", value = var.aws_region },
        { name = "AEGIS_ADMIN_API_KEY", value = var.admin_api_key },
        { name = "AEGIS_MARKETPLACE_MODE", value = var.marketplace_mode },
        { name = "AEGIS_MARKETPLACE_PRODUCT_CODE", value = var.marketplace_product_code },
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.aegis.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "aegis"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "aegis" {
  name            = "${var.name_prefix}-service"
  cluster         = aws_ecs_cluster.aegis.id
  task_definition = aws_ecs_task_definition.aegis.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    assign_public_ip = true
    subnets          = var.subnet_ids
    security_groups  = [aws_security_group.task.id]
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.aegis.arn
    container_name   = "aegis-guard"
    container_port   = 8080
  }

  depends_on = [aws_lb_listener.http]
}

output "proxy_endpoint" {
  description = "Base URL for OpenAI-compatible clients and /dashboard"
  value       = "http://${aws_lb.aegis.dns_name}"
}
