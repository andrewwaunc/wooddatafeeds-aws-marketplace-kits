output "service_endpoint" {
  description = "Base URL for AuditSnap API endpoints (/api/collect, /api/bundles/{id}/zip)"
  value       = "http://${aws_lb.auditsnap.dns_name}"
}

output "dashboard_url" {
  description = "AuditSnap Web Dashboard URL"
  value       = "http://${aws_lb.auditsnap.dns_name}/dashboard"
}
