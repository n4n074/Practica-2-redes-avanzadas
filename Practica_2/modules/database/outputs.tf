output "db_host" {
  value = docker_container.postgres.name
}
output "db_port" {
  value = var.db_port
}
output "db_name" {
  value = var.db_name
}
output "db_user" {
  value = var.db_user
  sensitive = true
}