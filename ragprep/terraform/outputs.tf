output "service_endpoint" {
  description = "Base URL for RAGPrep API endpoints (/v1/parse, /v1/chunk, /v1/s3/process)"
  value       = "http://${aws_lb.ragprep.dns_name}"
}

output "dashboard_url" {
  description = "RAGPrep Web Workbench URL"
  value       = "http://${aws_lb.ragprep.dns_name}/dashboard"
}
