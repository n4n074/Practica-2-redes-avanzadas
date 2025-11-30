variable "environment" {
  type = string
}
variable "minio_port" {
  type = number
}
variable "minio_console_port" {
  type = number
}
variable "minio_user" {
  type = string
  sensitive = false
}
variable "minio_password" {
  type = string
  sensitive = false
}
variable "network_name" {
    type = string
}