FROM nginx:alpine

# Kopiera HTML-filen
COPY index.html /usr/share/nginx/html/

# Kopiera nginx-konfiguration
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
