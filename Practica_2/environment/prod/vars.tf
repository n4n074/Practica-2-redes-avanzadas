variable "environment" {
  
  type = string
  
}
variable "network_name" {
  type = string
    
}

variable "minio_port" {
  type = number
}

variable "db_port" {
  type = number
}
variable "redis_port" {
  type = number
}

variable "app_instances" {
  type = number
}
variable "app_port" {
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

variable "minio_user" {
 
  type = string
 
}

variable "minio_console_port" {
  type = number
}

variable "minio_password" {
  
  type = string
  
}

variable "grafana_password" {
  
  type = string
  
}

variable "lb_port" {
  
  type = number
  
}



variable "prometheus_port" {
  
  type = number
  
}

variable "grafana_port" {
  
  type = number
  
}

variable "grafana_user" {
  
  type = string
  
}

