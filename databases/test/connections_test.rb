require_relative '../connection/mysql_controller'
require_relative '../connection/oracle_controller'
require_relative '../connection/postgresql_controller'

# Добавляем путь к корневой директории проекта
PROJECT_ROOT = File.expand_path(File.join(File.dirname(__FILE__), '..'))

def test_mysql_operations
  puts "ТЕСТИРОВАНИЕ MYSQL"

  begin
    mysql_conn = MySQLController.new(:mysql)
    
    puts "Подключение к MySQL установлено"
    puts "База данных: #{mysql_conn.connection.query_options[:database]}"
    puts "Хост: #{mysql_conn.connection.query_options[:host]}:#{mysql_conn.connection.query_options[:port]}"

    if mysql_conn.run_migrations
      puts "Миграции выполнены"
    else
      puts "Файлы миграций не найдены"
    end

    if mysql_conn.run_seeds
      puts "Все INSERT сиды выполнены"
    else
      puts "INSERT сиды не найдены"
    end

    mysql_conn.disconnect

  rescue => e
    puts "Ошибка: #{e.message}"
    puts e.backtrace if ENV['DEBUG']
  end
end

def test_oracle_operations
  puts "ТЕСТИРОВАНИЕ ORACLE"

  begin
    oracle_conn = OracleController.new(:oracle)
    
    puts "✓ Подключение к Oracle установлено"

    puts "Проверяем доступность миграций..."
    if oracle_conn.run_migrations
      puts "✓ Миграции выполнены"
    else
      puts "✗ Файлы миграций не найдены или произошла ошибка"
    end
    
    puts "Проверяем доступность сидов..."
    if oracle_conn.run_seeds
      puts "✓ Все INSERT сиды выполнены"
    else
      puts "✗ INSERT сиды не найдены или произошла ошибка"
    end
    
    oracle_conn.disconnect
    puts "✓ Отключение от Oracle"

  rescue LoadError => e
    puts "✗ Гем oci8 не установлен: #{e.message}"
  rescue => e
    puts "✗ Ошибка: #{e.message}"
    puts e.backtrace if ENV['DEBUG']
  end
  
  puts "=" * 50
end

def test_postgresql_operations
  puts "ТЕСТИРОВАНИЕ POSTGRESQL"

  begin
    pg_conn = PostgreSQLController.new(:postgresql)
    
    puts "Подключение к PostgreSQL установлено"
    puts "База данных: #{pg_conn.connection.db}"
    puts "Хост: #{pg_conn.connection.host}:#{pg_conn.connection.port}"
    
    if pg_conn.run_migrations
      puts "Миграции выполнены"
    else
      puts "Файлы миграций не найдены"
    end

    if pg_conn.run_seeds
      puts "Все INSERT сиды выполнены"
    else
      puts "INSERT сиды не найдены"
    end

    pg_conn.disconnect

  rescue LoadError => e
    puts "Гем pg не установлен: #{e.message}"
  rescue => e
    puts "Ошибка: #{e.message}"
    puts e.backtrace if ENV['DEBUG']
  end
end

if __FILE__ == $0
  # Показываем текущую директорию для отладки
  puts "Текущая директория: #{Dir.pwd}"
  puts "PROJECT_ROOT: #{PROJECT_ROOT}"
  
  test_mysql_operations
  test_oracle_operations  
  test_postgresql_operations
end