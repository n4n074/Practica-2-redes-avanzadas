output "redis_host" {
  value = docker_container.redis.name
}
output "redis_port" {
  value = var.redis_port
}