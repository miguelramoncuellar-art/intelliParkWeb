# ---------- Etapa 1: compilar Angular ----------
FROM node:22-alpine AS build
WORKDIR /app

# Dependencias (incluye las de desarrollo: Angular CLI las necesita para compilar)
COPY package*.json ./
RUN npm ci

# Código fuente y compilación de producción
COPY . .
RUN npm run build -- --configuration production --output-path dist/app

# ---------- Etapa 2: publicar con Apache ----------
FROM httpd:2.4-alpine

# Copia solo el resultado compilado (HTML, CSS, JS) a la carpeta pública de Apache
COPY --from=build /app/dist/app/browser/ /usr/local/apache2/htdocs/

# Configuración para que las rutas de Angular (/login, /dashboard...) no den 404
COPY apache/intellipark.conf /usr/local/apache2/conf/extra/intellipark.conf
RUN echo "Include conf/extra/intellipark.conf" >> /usr/local/apache2/conf/httpd.conf

# Puerto HTTP estándar dentro del contenedor
EXPOSE 80

# Mantiene Apache en primer plano
CMD ["httpd-foreground"]
