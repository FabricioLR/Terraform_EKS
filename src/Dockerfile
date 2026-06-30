FROM php:8.4-fpm-alpine AS app
COPY ./app /var/www
USER "www-data"
CMD ["php-fpm"]



FROM nginx:alpine AS web
COPY ./app /var/www
COPY nginx.conf /etc/nginx/conf.d/default.conf
WORKDIR /var/www


FROM nginx:alpine AS webdev
COPY ./app /var/www
COPY nginx.dev.conf /etc/nginx/conf.d/default.conf
WORKDIR /var/www