variable "aws_region" {
  type        = string
  description = "AWS region where AuditSnap deploys"
  default     = "us-east-1"
}

variable "name_prefix" {
  type        = string
  description = "Prefix applied to AWS resources"
  default     = "auditsnap"
}

variable "container_image" {
  type        = string
  description = "AWS Marketplace ECR image URI for AuditSnap"
  default     = "709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/auditsnap:1.0.0"
}

variable "marketplace_product_code" {
  type        = string
  description = "AWS Marketplace Product Code"
  default     = "pzpzv1eajdt9y6x8sar7ar5u"
}

variable "marketplace_product_sku" {
  type        = string
  description = "Optional AWS Marketplace Product SKU for License Manager CheckoutLicense"
  default     = ""
}

variable "marketplace_key_fingerprint" {
  type        = string
  description = "Optional AWS License Manager key fingerprint"
  default     = ""
}

variable "marketplace_billing_model" {
  type        = string
  description = "Marketplace billing integration mode (contract_with_usage or usage)"
  default     = "contract_with_usage"
}

variable "marketplace_mode" {
  type        = string
  description = "AWS Marketplace metering mode (enabled, dry_run, disabled)"
  default     = "enabled"
}

variable "collect_mode" {
  type        = string
  description = "Collection mode (aws or demo)"
  default     = "aws"
}

variable "aws_regions" {
  type        = string
  description = "Comma-separated AWS regions to audit"
  default     = "us-east-1"
}

variable "admin_api_key" {
  type        = string
  description = "Secret X-Admin-Key for /api/* and /dashboard endpoints (min 12 chars)"
  sensitive   = true
}

variable "signing_secret" {
  type        = string
  description = "Optional HMAC-SHA256 signing secret for evidence manifests"
  default     = ""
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
