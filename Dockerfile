FROM php:8.5-fpm-bookworm

ARG GROCY_VERSION=4.8.1

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    unzip \
    nginx \
    supervisor \
    libfreetype6-dev \
    libjpeg62-turbo-dev \
    libpng-dev \
    libicu-dev \
    libonig-dev \
    libzip-dev \
    libsqlite3-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j2 \
        gd \
        intl \
        mbstring \
        pdo_sqlite \
        zip \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /var/www/grocy

RUN curl -fL https://releases.grocy.info/latest \
      -o /tmp/grocy.zip \
    && unzip -q /tmp/grocy.zip -d /var/www/grocy \
    && rm /tmp/grocy.zip

RUN useradd -u 99 -g 100 -M -s /usr/sbin/nologin grocy \
    && chown -R grocy:users /var/www/grocy

COPY nginx.conf /etc/nginx/sites-available/default
COPY supervisord.conf /etc/supervisor/conf.d/grocy.conf
COPY php-fpm.conf /usr/local/etc/php-fpm.d/zz-grocy.conf

RUN mkdir -p /run/nginx /var/log/supervisor \
    && chown -R grocy:users /var/www/grocy/data

EXPOSE 80

CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/supervisord.conf"]
