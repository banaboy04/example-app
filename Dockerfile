# ---- Base image dengan PHP + Apache ----
FROM php:8.3-apache

# Enable mod_rewrite (Laravel butuh ini untuk routing)
RUN a2enmod rewrite

# Install dependencies sistem + ekstensi PHP yang umum dipakai Laravel
RUN apt-get update && apt-get install -y \
    git unzip libzip-dev \
    && docker-php-ext-install pdo pdo_mysql zip \
    && rm -rf /var/lib/apt/lists/*

# Install Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Set document root Apache ke folder /public milik Laravel
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf \
    && sed -ri 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

WORKDIR /var/www/html

# Copy source code
COPY . .

# Install dependency Laravel (tanpa dev untuk production image)
RUN composer install --no-dev --optimize-autoloader

# Permission untuk storage & cache (biar tidak error 500)
RUN chown -R www-data:www-data storage bootstrap/cache

EXPOSE 80

CMD ["apache2-foreground"]
