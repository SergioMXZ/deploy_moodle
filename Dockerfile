FROM php:8.2-apache

# Instalar dependencias del sistema
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libicu-dev \
    libxml2-dev \
    libzip-dev \
    libldap2-dev \
    libssl-dev \
    libcurl4-openssl-dev \
    libonig-dev \
    unzip \
    git \
    cron \
    && rm -rf /var/lib/apt/lists/*

# Configurar e instalar extensiones PHP requeridas por Moodle
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
    gd \
    intl \
    mysqli \
    opcache \
    soap \
    xml \
    zip \
    exif \
    mbstring \
    curl

# Habilitar mod_rewrite de Apache
RUN a2enmod rewrite

# Configurar PHP para Moodle
RUN { \
    echo 'max_input_vars = 5000'; \
    echo 'upload_max_filesize = 256M'; \
    echo 'post_max_size = 256M'; \
    echo 'memory_limit = 512M'; \
    echo 'max_execution_time = 300'; \
    } > /usr/local/etc/php/conf.d/moodle.ini

# Configurar OPcache
RUN { \
    echo 'opcache.enable=1'; \
    echo 'opcache.memory_consumption=128'; \
    echo 'opcache.max_accelerated_files=10000'; \
    echo 'opcache.revalidate_freq=60'; \
    } > /usr/local/etc/php/conf.d/opcache-recommended.ini

# Descargar Moodle 4.5 (ultima estable)
ENV MOODLE_VERSION=MOODLE_405_STABLE
RUN git clone --branch ${MOODLE_VERSION} --depth 1 https://github.com/moodle/moodle.git /var/www/html

# Crear directorio moodledata
RUN mkdir -p /var/moodledata \
    && chown -R www-data:www-data /var/moodledata \
    && chmod -R 775 /var/moodledata

# Permisos correctos para el directorio web
RUN chown -R www-data:www-data /var/www/html

# Configurar cron de Moodle (cada minuto)
RUN echo "* * * * * www-data /usr/local/bin/php /var/www/html/admin/cli/cron.php > /dev/null 2>&1" > /etc/cron.d/moodle-cron \
    && chmod 0644 /etc/cron.d/moodle-cron

# Script de entrada para iniciar cron + apache
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 80

ENTRYPOINT ["/entrypoint.sh"]
