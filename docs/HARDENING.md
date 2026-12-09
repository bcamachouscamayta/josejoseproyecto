# 06 · Endurecimiento: contenedor sin privilegios

## Problema
Un contenedor que corre como `root` agrava cualquier vulnerabilidad, y los logs sin límite pueden llenar el disco de la VM.

## Mejora aplicada
- Usuario `node` (sin privilegios) en el Dockerfile.
- `cap_drop: ALL` y `no-new-privileges` en el compose.
- Límite de memoria (`mem_limit: 1536m`).
- Rotación de logs: 3 archivos de 10 MB.
- Prueba de humo en el CI: levanta el contenedor, consulta `/status` y ejecuta `id`.

## Justificación
Reduce la superficie de ataque y estabiliza la operación, sin costo funcional.

## Verificación
- CI en verde con el paso "Prueba de humo del contenedor": Metro responde (`Metro respondió OK`) y el usuario es `uid=1000(node)`.
- El healthcheck del contenedor lo usa `deploy.sh` para el rollback automático.
- Es normal ver un `curl: (56) Connection reset by peer` en el primer intento de la prueba: Metro todavía está arrancando y el script reintenta cada 3 s hasta que `/status` responde.

## Alternativas descartadas
- **Nginx con HTTPS:** Expo Go usa `exp://` y la IP es privada, así que no hay certificado válido.
- **Swarm / Kubernetes:** sobredimensionado para una sola VM.

## Pendiente (requiere la VM)
- Verificar con `docker exec pastillero id`.
- Backup periódico del volumen `pastillero_data` si la app guarda datos.
