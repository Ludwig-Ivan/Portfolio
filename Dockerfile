# syntax=docker/dockerfile:1

# ---- Etapa 1: compilar el sitio estático con Astro ----
FROM node:24-alpine AS build

WORKDIR /app

# Copiar primero los manifiestos para aprovechar la caché de capas
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

# Copiar el resto del proyecto y generar dist/
COPY . .
RUN npm run build

# ---- Etapa 2: servir dist/ con nginx ----
FROM nginx:alpine AS runtime

# Render asigna el puerto mediante la variable PORT (10000 por defecto)
ENV PORT=10000

# La imagen oficial de nginx sustituye ${PORT} en las plantillas y escribe
# el resultado en /etc/nginx/conf.d/. Eliminamos la configuración por defecto
# para que no escuche en el puerto 80.
RUN rm -f /etc/nginx/conf.d/default.conf
COPY nginx/default.conf.template /etc/nginx/templates/default.conf.template

COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 10000

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- "http://127.0.0.1:${PORT}/" >/dev/null || exit 1

CMD ["nginx", "-g", "daemon off;"]
