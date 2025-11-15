#!/bin/bash

if [ ! -f "config/database.yml" ]; then
    mkdir -p config
    cat > config/database.yml << 'EOF'
# Конфигурация баз данных

mysql:
  adapter: mysql
  host: localhost
  port: 3306
  database: student
  username: root
  password: ""
  encoding: utf8mb4
  reconnect: true

postgresql:
  adapter: postgresql
  host: localhost
  port: 5432
  database: student
  username: postgres
  password: ""
  connect_timeout: 10

oracle:
  adapter: oracle
  host: localhost
  port: 1521
  database: XEPDB1
  username: system
  password: "123"
  privilege: SYSDBA
EOF
    echo "Создан config/database.yml"
fi

echo "Создание структуры папок..."
mkdir -p migrations/mysql
mkdir -p migrations/postgresql
mkdir -p migrations/oracle
mkdir -p seeds
mkdir -p logs

echo "Настройка баз данных завершена!"