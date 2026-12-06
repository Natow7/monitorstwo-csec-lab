
FROM debian:bullseye-slim

# Install packages required by Cacti.
# Bullseye is archived, so use Debian archive repositories.
RUN rm -f /etc/apt/sources.list.d/* \
    && printf '%s\n' \
       'deb http://archive.debian.org/debian bullseye main' \
       'deb http://archive.debian.org/debian-security bullseye-security main' \
       > /etc/apt/sources.list \
    && apt-get \
       -o Acquire::Check-Valid-Until=false \
       -o Acquire::Retries=5 \
       -o Acquire::http::Timeout=60 \
       update \
    && apt-get install -y --no-install-recommends \
       ca-certificates \
       nginx \
       php7.4-fpm php7.4-mysql php7.4-snmp php7.4-xml php7.4-mbstring \
       php7.4-gd php7.4-ldap php7.4-cli php7.4-curl php7.4-zip php7.4-gmp \
       snmp rrdtool default-mysql-client \
       git curl \
       libcap2-bin \
    && rm -rf /var/lib/apt/lists/*

# Configure PHP settings required by Cacti.
RUN printf '%s\n' \
    'memory_limit = 512M' \
    'max_execution_time = 60' \
    'date.timezone = UTC' \
    > /etc/php/7.4/fpm/conf.d/99-cacti.ini \
    && cp /etc/php/7.4/fpm/conf.d/99-cacti.ini \
          /etc/php/7.4/cli/conf.d/99-cacti.ini

# Download Cacti version 1.2.22.
RUN git clone --branch release/1.2.22 --depth 1 \
    https://github.com/Cacti/cacti.git /var/www/html/cacti \
    && chown -R www-data:www-data /var/www/html/cacti

# Configure database connection.
COPY config.php /var/www/html/cacti/include/config.php
RUN chown www-data:www-data /var/www/html/cacti/include/config.php

# Intentional lab misconfiguration: SUID capsh.
RUN CAPSH="$(dpkg -L libcap2-bin | grep '/capsh$' | head -n 1)" \
    && test -n "$CAPSH" \
    && chmod u+s "$CAPSH"

# Configure Nginx and container entrypoint.
COPY nginx-cacti.conf /etc/nginx/sites-available/default
COPY entrypoint.sh /entrypoint.sh
RUN chown root:root /entrypoint.sh \
    && chmod 555 /entrypoint.sh

EXPOSE 80

ENTRYPOINT ["/entrypoint.sh"]
