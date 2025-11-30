variable "environment" {
  description = "Nombre del entorno"
  type = string
}

variable "prometheus_port" {
  description = "Puerto de Prometheus"
  type = number
  default = 9090
}

variable "grafana_port" {
  description = "Puerto de Grafana"
  type = number
  default = 3000
}

variable "grafana_user" {
  description = "Usuario admin de Grafana"
  type = string
  default = "admin"
}

variable "grafana_password" {
  description = "Contraseña admin de Grafana"
  type = string
  sensitive = true
}

variable "app_ports" {
  description = "Puertos de las instancias de la aplicación"
  type = list(number)
}

variable "network_name" {
  description = "Nombre de la red Docker"
  type = string
}

variable "web_app_targets" {  
  
  description = "Lista de targets de aplicaciones web (nombre:puerto)"
  type        = list(string)
}