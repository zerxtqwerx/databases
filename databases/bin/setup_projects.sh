#!/bin/bash
chmod +x install_system_deps.sh
chmod +x install_gems.sh
chmod +x setup_databases.sh

./install_system_deps.sh

./install_gems.sh

./setup_databases.sh

echo "Установка завершена"
echo ""
echo "Следующие шаги:"
echo "1. Настройте базы данных (MySQL, PostgreSQL, Oracle)"
echo "2. Запустите миграции: ruby test/connections_test.rb"
echo "3. Запустите тесты: ruby test/student_list_db_test.rb"