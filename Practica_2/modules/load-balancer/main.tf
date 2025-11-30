terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

# Generar la configuración de Nginx para el load balancer
resource "local_file" "nginx_config" {
  content = templatefile("${path.module}/nginx.conf.tpl", {
    app_ports = var.app_ports
  })
  filename = "${path.module}/nginx-${var.environment}.conf"
  file_permission = "0644"
}

# Imagen de Nginx
resource "docker_image" "nginx_image" {
  name = "nginx:alpine"
  keep_locally = true
}

# Contenedor del load balancer
resource "docker_container" "load_balancer" {
  image = docker_image.nginx_image.image_id
  name = "${var.environment}-load-balancer"
  
  ports {
    internal = 80           
    external = var.lb_port  
  }
  
  volumes {
    host_path = abspath(local_file.nginx_config.filename)
    container_path = "/etc/nginx/conf.d/default.conf"
    
  }

  networks_advanced {
    name = var.network_name
  }

  depends_on = [local_file.nginx_config]
}