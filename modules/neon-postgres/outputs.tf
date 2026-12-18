output "project_id" {
  description = "Neon project ID."
  value       = neon_project.this.id
}

output "branch_id" {
  description = "ID of the project's default branch."
  value       = neon_project.this.branch.id
}

output "database_name" {
  description = "Name of the application database."
  value       = var.database_name
}

output "owner_role_name" {
  description = "Role that owns the database and runs migrations."
  value       = var.owner_role_name
}

output "app_role_name" {
  description = "Role the running service connects as."
  value       = neon_role.app.name
}

output "host" {
  description = "Direct (unpooled) host name of the primary compute."
  value       = neon_project.this.primary_compute.host
}

output "host_pooler" {
  description = "Pooled host name of the primary compute."
  value       = neon_project.this.primary_compute.host_pooler
}
