FROM php:8.2-apache

# Installation des dépendances système
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq-dev \
    libcurl4-openssl-dev \
    autoconf \
    g++ \
    make \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Installation des extensions PHP essentielles
RUN docker-php-ext-install -j$(nproc) pdo pdo_pgsql pgsql curl

# Installation de Redis
RUN pecl install redis && docker-php-ext-enable redis

# Configuration PHP pour Apache
RUN { \
    echo 'memory_limit=256M'; \
    echo 'max_execution_time=300'; \
    echo 'upload_max_filesize=100M'; \
    echo 'post_max_size=100M'; \
    echo 'display_errors=On'; \
    echo 'log_errors=On'; \
    echo 'error_log=/var/log/apache2/php-error.log'; \
} > "$PHP_INI_DIR/conf.d/apache-php.ini"

# Configuration Apache
RUN a2enmod rewrite && \
    a2enmod headers && \
    a2dismod mpm_event && \
    a2enmod mpm_prefork && \
    a2enmod cgi

# Ajouter configuration pour traiter .php files avec PHP-FPM ou mod_php
RUN { \
    echo '<FilesMatch \.php$>'; \
    echo '    SetHandler application/x-httpd-php'; \
    echo '</FilesMatch>'; \
} >> /etc/apache2/mods-available/dir.conf

# Copie des fichiers de configuration Apache
COPY ./apache/000-default.conf /etc/apache2/sites-available/000-default.conf
COPY ./apache/php.ini /usr/local/etc/php/conf.d/apache-custom.ini

# Définir le répertoire de travail
WORKDIR /var/www/html

# Exposer le port 80
EXPOSE 80

# Commande de démarrage
CMD ["apache2-foreground"]
