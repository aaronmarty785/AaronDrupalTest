FROM php:8.3-apache
RUN apt-get update && apt-get upgrade -y
RUN apt-get install -y vim libpng-dev libjpeg-dev libfreetype6-dev libwebp-dev git unzip curl wget bash-completion mariadb-client libxml2-dev
RUN docker-php-ext-configure gd --with-jpeg --with-freetype --with-webp
RUN docker-php-ext-install mysqli pdo_mysql gd opcache bcmath soap && docker-php-ext-enable mysqli pdo_mysql
RUN curl -sS https://getcomposer.org/installer | php && \
    mv composer.phar /usr/local/bin/composer
RUN a2enmod rewrite
RUN a2enmod headers
COPY .docker/000-default.conf /etc/apache2/sites-available/000-default.conf
COPY .docker/zzz-php.ini /usr/local/etc/php/conf.d/zzz-php.ini
# Add vendor/bin to the PATH for Drush
ENV PATH="/var/www/html/vendor/bin:${PATH}"
RUN service apache2 restart