#!/bin/bash
set -e

echo "== Avvio bootstrap di MariaDB =="

mkdir -p /var/lib/mysql /var/run/mysqld
chown -R mysql:mysql /var/lib/mysql /var/run/mysqld

# Configura bind-address per accettare connessioni remote
sed -i 's/^bind-address.*/bind-address = 0.0.0.0/' /etc/mysql/mariadb.conf.d/50-server.cnf

# Inizializzazione DB se vuoto
if [ ! -d /var/lib/mysql/mysql ]; then
    echo "Inizializzazione MariaDB..."
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql
fi

# Crea file di inizializzazione
INIT_FILE="/tmp/init.sql"
cat << EOSQL > $INIT_FILE
USE mysql;
DELETE FROM user WHERE User='';
DELETE FROM user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1', '%');
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
EOSQL

echo "Avvio di MariaDB con inizializzazione..."
exec mysqld --user=mysql --datadir=/var/lib/mysql --bind-address=0.0.0.0 --init-file="$INIT_FILE"
echo "== Bootstrap di MariaDB completato =="