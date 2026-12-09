ARG NODE_VERSION=20
FROM node:${NODE_VERSION}-slim

ENV EXPO_NO_TELEMETRY=1
WORKDIR /app

# Carpeta de datos y permisos para el usuario sin privilegios
RUN mkdir -p /app/data && chown -R node:node /app
USER node

# Dependencias primero (aprovecha caché de capas)
COPY --chown=node:node app/package*.json ./
RUN if [ -f package-lock.json ]; then npm ci; else npm install; fi

# Código de la app
COPY --chown=node:node app/ ./

EXPOSE 8085

HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=5 \
  CMD node -e "fetch('http://localhost:8085/status').then(r=>r.text()).then(t=>process.exit(t.includes('running')?0:1)).catch(()=>process.exit(1))"

CMD ["npx", "expo", "start", "--host", "lan", "--port", "8085"]
