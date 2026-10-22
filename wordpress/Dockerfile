FROM wordpress:7.1.3-php8.5-fpm-alpine
RUN set -ex; \
	  apk add --no-cache --virtual .build-deps $PHPIZE_DEPS; \
    pecl install redis; \
    docker-php-ext-enable redis; \
    rm -r /tmp/pear; \
    apk del --no-network .build-deps
COPY php/idems.ini /usr/local/etc/php/conf.d/idems.ini
COPY fpm/idems.conf /usr/local/etc/php-fpm.d/z-idems.conf
