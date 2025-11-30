variable "environment" {
  type = string
}
variable "db_name" {
  type = string
  
}

variable "db_user" {
  type = string
}

variable "db_password" {
  type = string
  sensitive = true
}
variable "db_port" {
  type = number
}
variable "network_name" {
  type = string
}