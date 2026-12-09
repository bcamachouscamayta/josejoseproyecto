# 07 · Monitoreo: Prometheus, Node Exporter, cAdvisor y Grafana

## Objetivo
Observar el estado de la VM y de los contenedores para detectar consumo de recursos, caídas y cuellos de botella.

## Arquitectura
Compose separado de infraestructura (`docker-compose.monitoring.yml`), independiente del compose de la app. Un error de monitoreo no puede afectar el despliegue de `pastillero`.

| Componente | Qué hace |
|---|---|
| Node Exporter | Métricas del host: CPU, memoria, disco y red |
| cAdvisor | Métricas por contenedor: CPU, memoria y red |
| Prometheus | Recolecta cada 15 s, guarda 7 días y evalúa alertas |
| Grafana | Dashboards sobre Prometheus |

## Qué se monitorea y cómo se interpreta

| Qué mirar | Consulta (PromQL) | Cómo leerlo |
|---|---|---|
| CPU de la VM | `100 - avg(rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100` | Sostenido por encima de 85% indica falta de CPU |
| Memoria disponible | `node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes * 100` | Por debajo de 10% hay riesgo de que el kernel mate procesos |
| Disco | `100 - node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"} * 100` | Imágenes Docker y logs lo llenan |
| Memoria de la app | `container_memory_working_set_bytes{name="pastillero"}` | Cerca de 1536 MB (`mem_limit`), Docker mata el contenedor |
| CPU de la app | `rate(container_cpu_usage_seconds_total{name="pastillero"}[5m])` | 1.0 equivale a un núcleo completo |
| Caídas | `up` | 0 significa que el servicio no responde |

## Alertas (`monitoring/prometheus/alerts.yml`)
- **InstanciaCaida**: un target no responde durante 1 min.
- **CPUAlta**: CPU de la VM sobre 85% durante 5 min.
- **DiscoLlenandose**: disco raíz sobre 85% durante 10 min.
- **PastilleroCaido**: el contenedor `pastillero` no se ve hace más de 1 min.

## Métricas propias (`/metrics`)
No se implementó. Metro (Expo) no expone métricas en formato Prometheus. La salud de la app se observa con las métricas del contenedor (cAdvisor) y el healthcheck de Docker.

## Decisiones y excepciones
- Prometheus escucha solo en `127.0.0.1:9090`: no se expone fuera de la VM.
- Grafana usa una contraseña definida en `.env` (`GRAFANA_PASSWORD`), fuera del repo, y tiene el registro de usuarios deshabilitado.
- cAdvisor monta `/`, `/sys` y `/var/lib/docker` (todo en solo lectura), por lo que no aplica `cap_drop: ALL` del punto 06. Es una excepción justificada: solo lee métricas.
- El CD no despliega el monitoreo: se levanta una vez a mano y `restart: unless-stopped` lo mantiene tras reinicios.

## Puesta en marcha
```bash
cp .env.example .env     # editar HOST_IP y GRAFANA_PASSWORD
docker compose -f docker-compose.monitoring.yml up -d
docker compose -f docker-compose.monitoring.yml ps
```
- Prometheus: `http://localhost:9090/targets` (en la VM). Los 3 targets deben estar UP.
- Grafana: `http://<HOST_IP>:3000`. Importar dashboards `1860` (Node Exporter Full) y uno de cAdvisor desde grafana.com/dashboards.

## Validación
El workflow `monitoring-check.yml` valida el compose y la configuración de Prometheus (`promtool`) en cada cambio de `monitoring/**`.

## Evidencia
| # | Evidencia | Estado |
|---|---|---|
| 1 | Monitoring check en verde | Hecho |
| 2 | Prometheus → Targets con los 3 en UP | Pendiente (VM) |
| 3 | Dashboard de Node Exporter | Pendiente (VM) |
| 4 | Dashboard de cAdvisor con `pastillero` | Pendiente (VM) |
| 5 | Prometheus → Alerts con las reglas cargadas | Pendiente (VM) |
