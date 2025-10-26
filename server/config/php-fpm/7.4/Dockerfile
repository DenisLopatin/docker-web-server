ARG PHP_VERSION=7.4
ARG UID=1000
ARG GID=1000

FROM php:${PHP_VERSION}-fpm

ARG PHP_VERSION
ARG UID
ARG GID
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends libfcgi-bin git unzip && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

RUN set -x \
    && groupmod -o -g "$GID" www-data || groupadd -g "$GID" www-data \
    && usermod -o -u "$UID" -g "$GID" www-data

COPY --from=mlocati/php-extension-installer /usr/bin/install-php-extensions /usr/local/bin/
COPY --from=composer:latest /usr/bin/composer /usr/local/bin/composer

RUN install-php-extensions \
    xdebug \
    bcmath \
    bz2 \
    calendar \
    ctype \
    curl \
    dba \
    dom \
    enchant \
    exif \
    gd \
    gettext \
    gmp \
    iconv \
    intl \
    mbstring \
    opcache \
    pcntl \
    pdo \
    pdo_mysql \
    pdo_pgsql \
    pdo_sqlite \
    pgsql \
    phar \
    posix \
    session \
    simplexml \
    soap \
    sockets \
    tidy \
    tokenizer \
    xml \
    xmlwriter \
    xsl \
    zip \
    apcu \
    igbinary \
    memcached \
    msgpack \
    redis \
    imagick \
    imap \
    amqp \
    ldap \
    uuid \
    yaml \
    fileinfo \
    mysqli \
    filter \
    ftp \
    rdkafka \
    protobuf \
    ssh2 \
    ds

RUN apt-get clean && rm -rf /var/lib/apt/lists/*

USER ${UID}:${GID}

CMD ["php-fpm"]
