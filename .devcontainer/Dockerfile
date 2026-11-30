FROM docker.io/serversideup/php:8.4-fpm-apache

USER root

# Install system dependencies
RUN apt-get update && apt-get install -y \
    unzip \
    less \
    mariadb-client \
    git \
    curl \
    zip \
    jq \
    sudo \
    gnupg \
    ca-certificates \
    rsync \
    && rm -rf /var/lib/apt/lists/*

RUN install-php-extensions imagick

COPY --from=docker.io/library/node:22-trixie-slim /usr/local/bin/node /usr/local/bin/node
COPY --from=docker.io/library/node:22-trixie-slim /usr/local/lib/node_modules /usr/local/lib/node_modules
COPY --from=docker.io/wordpress:cli-2.12.0-php8.4 /usr/local/bin/wp /usr/local/bin/wp
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# --- USER CONFIGURATION START ---
# Define default UID/GID 
# Used for Podman setups to ensure www-data matches host user permissions. Not needed for Docker Desktop.
ARG USER_UID=1000
ARG USER_GID=1000

# Modify the EXISTING www-data user to match the ARG UID/GID
# This is cleaner than creating a new user and avoids conflicts with the base image
RUN docker-php-serversideup-set-id www-data ${USER_UID}:${USER_GID} \
 && docker-php-serversideup-set-file-permissions --owner ${USER_UID}:${USER_GID} \
 && mkdir -p /home/www-data \
 && chown www-data:www-data /home/www-data \
 && chmod 755 /home/www-data \
 && usermod -d /home/www-data -s /bin/bash www-data

# Create home subdirectories
RUN mkdir -p /home/www-data/bin \
 && mkdir -p /home/www-data/keys \
 && mkdir -p /home/www-data/.wp-cli \
 && chown -R www-data:www-data /home/www-data \
 && chmod -R 755 /home/www-data

# Copy MySQL SSL Conf & WP CLI config.yml
COPY /config/wpcli.config.yml /home/www-data/.wp-cli/config.yml
COPY /config/mariadb.my.cnf /home/www-data/.my.cnf

# Set .my.cnf file permissions
RUN chown www-data:www-data /home/www-data/.my.cnf \
 && chmod 600 /home/www-data/.my.cnf

# Allow www-data to use sudo (Needed for WP-CLI scripts)
RUN echo "www-data ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Set Apache document root to WordPress installation path
WORKDIR /var/www/html

# Increase PHP memory limit and download wordpress core
RUN php -d memory_limit=512M /usr/local/bin/wp core download --allow-root

# Ensure WordPress directories exist in the image for mounting
RUN mkdir -p /var/www/html/wp-content/themes/ \
 && mkdir -p /var/www/html/wp-content/plugins/ \
 && mkdir -p /var/www/html/wp-content/uploads/

# Ensure /var/www/html ownership and permissions
# 777 on mounted dirs ensures write access regardless of UID timing
RUN chmod -R 777 /var/www/html/wp-content/themes/ \
 && chmod -R 777 /var/www/html/wp-content/plugins/ \
 && chmod -R 777 /var/www/html/wp-content/uploads/ \
 && chown -R www-data:www-data /var/www/html

# Install Adminer
RUN curl -L https://www.adminer.org/latest.php -o /var/www/html/db.php

ENV APACHE_DOCUMENT_ROOT=/var/www/html \
    PHP_UPLOAD_MAX_FILE_SIZE=256M \
    PHP_POST_MAX_SIZE=256M \
    MEROS_ENVIRONMENT=true

# Set the default user to www-data
USER www-data