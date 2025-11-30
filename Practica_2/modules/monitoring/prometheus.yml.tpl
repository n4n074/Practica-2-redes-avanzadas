global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  
  - job_name: 'web-app'
    static_configs:
      - targets: ${web_app_targets}
    metrics_path: '/metrics'

  