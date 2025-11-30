output "prometheus_url" {
  description = "URL de Prometheus"
  value = "http://localhost:${var.prometheus_port}"
}

output "grafana_url" {
  description = "URL de Grafana"
  value = "http://localhost:${var.grafana_port}"
}

