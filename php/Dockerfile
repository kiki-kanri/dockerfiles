# syntax=docker/dockerfile

# Set args
ARG PHP_VERSION

FROM php:${PHP_VERSION}-fpm-trixie

# Install packages and extensions in one layer.
ADD --chmod=0700 https://github.com/mlocati/docker-php-extension-installer/releases/latest/download/install-php-extensions /usr/local/bin/
RUN --mount=type=bind,source=install.sh,target=/tmp/build/install.sh \
    --mount=type=bind,source=extensions.txt,target=/tmp/build/extensions.txt \
    bash /tmp/build/install.sh

# Apply runtime defaults after extension installation so edits reuse build layers.
COPY --chmod=0644 ./security.ini /usr/local/etc/php/conf.d/50-security.ini
COPY --chmod=0644 ./security-fpm.conf /usr/local/etc/php-fpm.d/50-security.conf

# Timezone
ONBUILD ARG TZ
ONBUILD ENV TZ="${TZ}"
ONBUILD RUN ln -snf "/usr/share/zoneinfo/${TZ}" /etc/localtime && \
            echo "${TZ}" >/etc/timezone
