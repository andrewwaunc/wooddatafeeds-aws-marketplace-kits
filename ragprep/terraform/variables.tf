variable "aws_region" {
  type        = string
  description = "AWS region where RAGPrep runs"
  default     = "us-east-1"
}

variable "name_prefix" {
  type        = string
  description = "Prefix applied to AWS resources"
  default     = "ragprep"
}

variable "container_image" {
  type        = string
  description = "AWS Marketplace ECR image URI for RAGPrep"
  default     = "709825985650.dkr.ecr.us-east-1.amazonaws.com/wood-data-feeds/ragprep:1.0.0"
}

variable "marketplace_product_code" {
  type        = string
  description = "AWS Marketplace Product Code"
  default     = "wmqfwrfzn8unnxdk12gqyshj"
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

variable "pii_mode" {
  type        = string
  description = "Default PII handling mode (redact, tokenize, off)"
  default     = "redact"
}

variable "s3_bucket_name" {
  type        = string
  description = "Optional S3 bucket name for /v1/s3/process access"
  default     = ""
}

variable "admin_api_key" {
  type        = string
  description = "Secret X-Admin-Key for /v1/* and /dashboard endpoints (min 12 chars)"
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
