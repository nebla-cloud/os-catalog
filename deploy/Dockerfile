# Serves the published lists at catalog.nebla.dev. Coolify builds this from the `published` branch.
FROM nginx:1.31.11-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY v1 /usr/share/nginx/html/v1
EXPOSE 80
