variable "environment"{
    type = string
}
variable "app_instances" {
    type = number
    default = 2
}
variable "app_port" {
    type = number
}
variable "db_host" {
    type = string
}
variable "db_port" {
    type = number
}

variable "db_name" {
    type = string
}
variable "db_user" {
    type = string
}
variable "db_password" {
    type = string
}
variable "redis_host" {
    type = string
}
variable "redis_port" {
    type = number
}
variable "minio_endpoint" {
    type = string
}
variable "minio_user" {
    type = string
}         
variable "minio_password" {
    type = string
}
variable "network_name" {
    type = string
}

variable "lb_host" {
  description = "Nombre del host del Load Balancer"
  type = string
}

variable "lb_port" {
  description = "Puerto del Load Balancer"
  type = number
  
}

variable "minio_public_port" {  
  description = "Puerto público de MinIO (para acceso desde el navegador)"
  type = number
}