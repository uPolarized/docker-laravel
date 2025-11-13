

FROM php:8.2-fpm


ENV DEBIAN_FRONTEND=noninteractive
ENV COMPOSER_ALLOW_SUPERUSER=1


RUN set -eux; \
    apt-get update -o Acquire::Retries=5 --allow-releaseinfo-change || true; \
    for i in 1 2 3 4 5; do \
        apt-get update -o Acquire::Retries=5 --allow-releaseinfo-change && \
        apt-get install -y --no-install-recommends --fix-missing \
            ca-certificates \
            gnupg \
            dirmngr \
            apt-transport-https \
            lsb-release \
            wget \
            curl \
            git \
            zip \
            unzip \
            build-essential \
            libpng-dev \
            libjpeg62-turbo-dev \
            libfreetype6-dev \
            libonig-dev \
            libxml2-dev \
            libzip-dev \
        && apt-get -y --fix-broken install \
        && break || (echo "❌ apt install failed, retry $i/5" && sleep 5); \
    done; \
    docker-php-ext-configure gd --with-freetype --with-jpeg; \
    docker-php-ext-install -j1 pdo_mysql mbstring exif pcntl bcmath gd zip; \
    apt-get remove -y --purge build-essential; \
    apt-get autoremove -y; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*;


COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www

COPY ./src /var/www


RUN chown -R www-data:www-data /var/www \
 && chmod -R 755 /var/www

EXPOSE 8000

CMD ["php", "artisan", "serve", "--host=0.0.0.0", "--port=8000"]

ENV MAKEFLAGS="-j1"
