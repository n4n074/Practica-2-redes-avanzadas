variable "environment" {
  type = string
}

variable "lb_port" {
  type = number
}

variable "app_ports" {
  type = list(number)
}

variable "network_name" {
  type = string
}