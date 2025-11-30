terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

# Generar configuración de Prometheus
resource "local_file" "prometheus_config" {
  content = templatefile("${path.module}/prometheus.yml.tpl", {
    environment = var.environment
    web_app_targets = jsonencode(var.web_app_targets)
  })
  filename = "${path.module}/prometheus.yml"
}



# Volumen para Prometheus
resource "docker_volume" "prometheus_data" {
  name = "${var.environment}-prometheus-data"
}

# Volumen para Grafana
resource "docker_volume" "grafana_data" {
  name = "${var.environment}-grafana-data"
}



resource "docker_image" "prometheus_image" {
  name = "prom/prometheus:latest"
  keep_locally = true
}

resource "docker_container" "prometheus_container" {
  image = docker_image.prometheus_image.image_id
  name = "${var.environment}-prometheus"
  
  ports {
    internal = 9090
    external = var.prometheus_port
  }
  
  
  volumes {
    host_path = abspath("${path.module}/prometheus.yml")
    container_path = "/etc/prometheus/prometheus.yml"
    read_only = true
  }
  
  # Datos (volumen Docker)
  volumes {
    volume_name = docker_volume.prometheus_data.name
    container_path = "/prometheus"
  }
  
  command = [
    "--config.file=/etc/prometheus/prometheus.yml",
    "--storage.tsdb.path=/prometheus",
    "--web.console.libraries=/usr/share/prometheus/console_libraries",
    "--web.console.templates=/usr/share/prometheus/consoles"
  ]
  
  networks_advanced {
    name = var.network_name
  }
  
  depends_on = [local_file.prometheus_config]
}

# ============ GRAFANA ============

resource "docker_image" "grafana_image" {
  name = "grafana/grafana:latest"
  keep_locally = true
}

resource "docker_container" "grafana_container" {
  image = docker_image.grafana_image.image_id
  name = "${var.environment}-grafana"
  
  user = "472:472"
  
  ports {
    internal = 3000
    external = var.grafana_port
  }
  
  env = [
    "GF_SECURITY_ADMIN_USER=${var.grafana_user}",
    "GF_SECURITY_ADMIN_PASSWORD=${var.grafana_password}",
    "GF_USERS_ALLOW_SIGN_UP=false"
  ]
  
  # Usar volumen Docker en lugar de directorio del host
  volumes {
    volume_name = docker_volume.grafana_data.name
    container_path = "/var/lib/grafana"
  }
  
  networks_advanced {
    name = var.network_name
  }
  
  depends_on = [docker_container.prometheus_container]
}