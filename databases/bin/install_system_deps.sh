#!/bin/bash

if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    # Linux
    if command -v apt-get &> /dev/null; then
        # Debian/Ubuntu
        sudo apt-get update
        sudo apt-get install -y \
            mysql-server \
            mysql-client \
            libmysqlclient-dev \
            postgresql \
            postgresql-contrib \
            libpq-dev \
            oracle-instantclient-basic \
            oracle-instantclient-devel \
            build-essential \
            git
        
    elif command -v yum &> /dev/null; then
        # CentOS/RHEL
        echo "Установка для CentOS/RHEL..."
        sudo yum install -y \
            mysql-server \
            mysql-devel \
            postgresql-server \
            postgresql-devel \
            oracle-instantclient-basic \
            oracle-instantclient-devel \
            gcc \
            gcc-c++ \
            git
    fi

elif [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    echo "Установка для macOS..."
    if command -v brew &> /dev/null; then
        brew install \
            mysql \
            postgresql \
            oracle-instant-client \
            git
    else
        echo "Ошибка: Homebrew не установлен. Установите Homebrew сначала."
        exit 1
    fi

elif [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
    # Windows
    echo "Для Windows установите вручную:"
    echo "1. MySQL: https://dev.mysql.com/downloads/mysql/"
    echo "2. PostgreSQL: https://www.postgresql.org/download/windows/"
    echo "3. Oracle Instant Client: https://www.oracle.com/database/technologies/instant-client/downloads.html"
    echo "4. Git: https://git-scm.com/download/win"
    exit 0
else
    echo "Неизвестная ОС: $OSTYPE"
    exit 1
fi