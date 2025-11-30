output "load_balancer_url" {
  description = "URL del load balancer"
  value = "http://localhost:${var.lb_port}"
}

