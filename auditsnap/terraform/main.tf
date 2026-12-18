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

resource "aws_cloudwatch_log_group" "auditsnap" {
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
      "iam:GetAccountPasswordPolicy",
      "iam:GetAccountSummary",
      "cloudtrail:DescribeTrails",
      "cloudtrail:GetTrailStatus",
      "kms:ListKeys",
      "kms:DescribeKey",
      "kms:GetKeyRotationStatus",
      "s3:ListAllMyBuckets",
      "s3:GetBucketPublicAccessBlock",
      "s3:GetBucketEncryption",
      "s3:GetBucketVersioning",
      "rds:DescribeDBInstances",
      "ec2:GetEbsEncryptionByDefault",
      "ec2:DescribeVolumes",
      "ec2:DescribeVpcs",
      "ec2:DescribeFlowLogs",
      "guardduty:ListDetectors",
      "guardduty:GetDetector",
      "ecr:DescribeRepositories",
    ]
    resources = ["*"]
  }

  statement {
    effect = "Allow"
    actions = [
      "aws-marketplace:RegisterUsage",
      "aws-marketplace:MeterUsage",
      "license-manager:CheckoutLicense",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "task" {
  name   = "${var.name_prefix}-readonly-evidence"
  role   = aws_iam_role.task.id
  policy = data.aws_iam_policy_document.task_permissions.json
}

resource "aws_security_group" "alb" {
  name        = "${var.name_prefix}-alb-sg"
  description = "Allow HTTP inbound to AuditSnap ALB"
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
  description = "Allow traffic from ALB to AuditSnap ECS tasks"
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

resource "aws_lb" "auditsnap" {
  name               = substr(replace(var.name_prefix, "_", "-"), 0, 32)
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.subnet_ids
}

resource "aws_lb_target_group" "auditsnap" {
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
  load_balancer_arn = aws_lb.auditsnap.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.auditsnap.arn
  }
}

resource "aws_ecs_cluster" "auditsnap" {
  name = "${var.name_prefix}-cluster"
}

resource "aws_ecs_task_definition" "auditsnap" {
  family                   = "${var.name_prefix}-task"
  cpu                      = "512"
  memory                   = "1024"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  execution_role_arn       = aws_iam_role.task_execution.arn
  task_role_arn            = aws_iam_role.task.arn

  container_definitions = jsonencode([
    {
      name      = "auditsnap"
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
        { name = "AUDITSNAP_COLLECT_MODE", value = var.collect_mode },
        { name = "AUDITSNAP_AWS_REGIONS", value = var.aws_regions },
        { name = "AUDITSNAP_ADMIN_API_KEY", value = var.admin_api_key },
        { name = "AUDITSNAP_SIGNING_SECRET", value = var.signing_secret },
        { name = "AUDITSNAP_AWS_REGION", value = var.aws_region },
        { name = "AUDITSNAP_MARKETPLACE_MODE", value = var.marketplace_mode },
        { name = "AUDITSNAP_MARKETPLACE_BILLING_MODEL", value = var.marketplace_billing_model },
        { name = "AUDITSNAP_MARKETPLACE_PRODUCT_CODE", value = var.marketplace_product_code },
        { name = "AUDITSNAP_MARKETPLACE_PRODUCT_SKU", value = var.marketplace_product_sku },
        { name = "AUDITSNAP_MARKETPLACE_KEY_FINGERPRINT", value = var.marketplace_key_fingerprint },
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.auditsnap.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "auditsnap"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "auditsnap" {
  name            = "${var.name_prefix}-service"
  cluster         = aws_ecs_cluster.auditsnap.id
  task_definition = aws_ecs_task_definition.auditsnap.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    assign_public_ip = true
    subnets          = var.subnet_ids
    security_groups  = [aws_security_group.task.id]
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.auditsnap.arn
    container_name   = "auditsnap"
    container_port   = 8080
  }

  depends_on = [aws_lb_listener.http]
}
