#!/bin/bash

if ! command -v ruby &> /dev/null; then
    echo "Ошибка: Ruby не установлен. Установите Ruby сначала."
    exit 1
fi

if ! command -v bundle &> /dev/null; then
    gem install bundler
fi

if [ ! -f "Gemfile" ]; then
    cat > Gemfile << 'EOF'
source 'https://rubygems.org'

# Основные гемы для работы с базами данных
gem 'mysql2', '~> 0.5.0'
gem 'pg', '~> 1.4.0'
gem 'oci8', '~> 2.2.0'

# Гемы для разработки и тестирования
gem 'rake', '~> 13.0'
gem 'rspec', '~> 3.0'
gem 'yard', '~> 0.9.0'

# Гемы для работы с YAML и файлами
gem 'yaml', '~> 0.2.0'

# Гем для логирования
gem 'logger', '~> 1.5.0'

group :development do
  gem 'pry', '~> 0.14.0'
  gem 'rubocop', '~> 1.0'
end
EOF
    echo "Создан Gemfile"
fi

bundle install

gem install mysql2 -v '~> 0.5.0'
gem install pg -v '~> 1.4.0'
gem install oci8 -v '~> 2.2.0'
gem install logger -v '~> 1.5.0'

echo "Ruby гемы установлены"