FROM php:8.3-fpm-bookworm AS builder
ARG MOODLE_VERSION=4.5.14
RUN apt-get update
RUN apt-get install -y --no-install-recommends \
      curl \
      git \
      libfreetype6-dev \
      libicu-dev \
      libjpeg-dev \
      libpng-dev \
      libpq-dev \
      libxml2-dev \
      libyaml-dev \
      libzip-dev \
      zlib1g-dev
RUN docker-php-ext-install -j$(nproc) \
      exif \
      gd \
      intl \
      pcntl \
      pgsql \
      pdo_pgsql \
      soap \
      zip
RUN pecl channel-update pecl.php.net
RUN yes '' | pecl install redis yaml
RUN docker-php-ext-enable redis.so yaml.so
RUN git clone --depth 1 --branch v${MOODLE_VERSION} https://github.com/moodle/moodle.git /opt/idems/moodle
COPY cookiesamesite.patch /staging/
RUN git -C /opt/idems/moodle apply /staging/cookiesamesite.patch
RUN rm -rf /opt/idems/moodle/.git
COPY plugins.* /staging/
RUN /staging/plugins.sh
COPY config.php /opt/idems/moodle/config.php

FROM php:8.3-fpm-bookworm
RUN apt-get update && apt-get install --yes --no-install-recommends \
      gettext-base \
      libfreetype6 \
      libicu72 \
      libjpeg62-turbo \
      libpng16-16 \
      libpq5 \
      libyaml-0-2 \
      libzip4 \
      zlib1g \
    && rm -rf /var/lib/apt/lists/*
COPY --from=builder /usr/local/lib/php/extensions /usr/local/lib/php/extensions
COPY --from=builder /usr/local/etc/php/conf.d /usr/local/etc/php/conf.d
COPY --from=builder --chown=www-data:www-data /opt/idems/moodle /var/www/html
COPY cron.sh entrypoint.sh /opt/idems/
COPY idems-php.ini /usr/local/etc/php/conf.d/
RUN mkdir -p /var/www/moodledata \
    && chown www-data:www-data /var/www/moodledata
ENTRYPOINT ["/opt/idems/entrypoint.sh"]
CMD ["php-fpm"]
