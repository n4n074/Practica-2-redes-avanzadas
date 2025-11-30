output "app_container_ids" {
  description = "IDs de los contenedores de la aplicación"
  value = docker_container.web_app[*].id
}

output "app_container_names" {
  description = "Nombres de los contenedores de la aplicación"
  value = docker_container.web_app[*].name
}

output "app_ports" {
  description = "Puertos de las instancias de la aplicación"
  value = [for i in range(var.app_instances) : var.app_port + i]
}

output "app_urls" {
  description = "URLs locales de las instancias web"
  value = [for i in range(var.app_instances) : "http://localhost:${var.app_port + i}"]
}