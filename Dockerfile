FROM php:8.3-cli-bookworm

# Cai dat thu vien can thiet
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    libzip-dev \
    && docker-php-ext-install pdo_mysql mysqli bcmath zip \
    && rm -rf /var/lib/apt/lists/*

# Cai dat Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Thu muc lam viec
WORKDIR /app

EXPOSE 8000

# Khoi dong Laravel
CMD ["php", "artisan", "serve", "--host=0.0.0.0", "--port=8000"]