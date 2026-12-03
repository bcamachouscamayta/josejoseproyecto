# proyecto_final — Pastillero Electrónico (DDyS)

Aplicación mobile desarrollada con **Expo / React Native** (`expo`, `react-native`, `react-native-svg`, `paho-mqtt`) para el monitoreo de toma de pastillas, registro de dosis y alarmas programadas en adultos mayores.

## Ejecución con Docker y Docker Compose

### Levantar el entorno desde cero
docker compose down -v
docker compose up -d --build
docker compose ps

### Iniciar Expo (Metro) de forma interactiva
docker exec -it pastillero_electronico_app npx expo start --lan
(Para salir de Expo sin apagar el contenedor, presioná Ctrl + C.)

### Criterios resueltos
- Runtime y dependencias: node:22-bookworm-slim con npm ci desde package.json y package-lock.json.
- Variables de entorno: NODE_ENV, EXPO_NO_TELEMETRY, EXPO_DEVTOOLS_LISTEN_ADDRESS, REACT_NATIVE_PACKAGER_HOSTNAME y TZ.
- Persistencia: volúmenes nombrados para node_modules y datos, montaje de /app y restart: unless-stopped.
- Red y puertos: red bridge proyecto_final_pastillero_net y puertos 8085 (interno 8085 (interno 8081)) y 19000-19002 (con 8082 si el 8085 (interno 8085 (interno 8081)) está ocupado).

## Registro de imágenes (GHCR)
- Convención de nombres y tags: ghcr.io/bcamachouscamayta/proyecto_final-pastillero:<tag> (v1.0.0 para la versión publicada y latest para la última versión estable).
- Descargar y ejecutar sin reconstruir:
  docker compose pull && docker compose up -d
