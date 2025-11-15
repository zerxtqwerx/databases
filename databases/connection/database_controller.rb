require 'yaml'
require 'fileutils'

class DatabaseController 
  attr_reader :connection, :adapter_name

  def initialize(adapter_name)
    @adapter_name = adapter_name
    @connection = connect
  end

  def connect
    config = load_config
    establish_connection(config)
  end

  def load_config
    # Используем абсолютный путь к config/database.yml
    config_file = File.expand_path(File.join(File.dirname(__FILE__), '..', 'config', 'database.yml'))
    
    puts "Ищем конфиг по пути: #{config_file}" # для отладки

    unless File.exist?(config_file)
      raise "Файл конфигурации не найден: #{config_file}"
    end

    full_config = YAML.load_file(config_file, aliases: true, fallback: {})
    
    config = full_config[@adapter_name.to_s] || 
             full_config['development']&.[](@adapter_name.to_s) ||
             full_config['test']&.[](@adapter_name.to_s) ||
             full_config['production']&.[](@adapter_name.to_s)
    
    unless config
      available_keys = full_config.keys.join(', ')
      raise "Конфигурация для #{@adapter_name} не найдена в #{config_file}. Доступные ключи: #{available_keys}"
    end
    
    puts "Найдена конфигурация для #{@adapter_name}" # для отладки
    config
  end

  def establish_connection(config)
    raise NotImplementedError, "Метод #{__method__} должен быть реализован в подклассе"
  end

  def execute_sql_file(file_path)
    unless File.exist?(file_path)
      puts "Файл не найден: #{file_path}"
      return false
    end
    
    puts "Читаем файл: #{file_path}"
    sql_content = File.read(file_path)
    
    # Простой парсинг - разбиваем по точкам с запятой
    queries = sql_content.split(';').map(&:strip).reject(&:empty?)
    
    puts "Найдено запросов: #{queries.size}"
    
    queries.each do |query|
      next if query.empty? || query.start_with?('--')
      
      begin
        puts "Выполняем: #{query[0..50]}..."
        execute_query(query)
        puts "✓ Успешно"
      rescue => e
        puts "✗ Ошибка: #{e.message}"
        # Продолжаем выполнение следующих запросов
      end
    end
    
    true
  end

  def run_migrations
    # Используем абсолютный путь к миграциям
    migrations_dir = File.expand_path(File.join(File.dirname(__FILE__), '..', 'migrations', @adapter_name.to_s))
    puts "Ищем миграции в: #{migrations_dir}"
    
    return false unless Dir.exist?(migrations_dir)

    migration_files = Dir[File.join(migrations_dir, '*.sql')].sort
    puts "Найдено файлов миграций: #{migration_files.size}"
    
    return false if migration_files.empty?
    
    migration_files.each do |file|
      puts "Выполнение миграции: #{File.basename(file)}"
      execute_sql_file(file)
    end
    
    true
  end

  def run_seeds
    # Используем абсолютный путь к сидам
    seeds_dir = File.expand_path(File.join(File.dirname(__FILE__), '..', 'seeds'))
    puts "Ищем сиды в: #{seeds_dir}"
    
    return false unless Dir.exist?(seeds_dir)

    seed_files = Dir[File.join(seeds_dir, '*.sql')].sort
    puts "Найдено файлов сидов: #{seed_files.size}"
    
    return false if seed_files.empty?
    
    seed_files.each do |file|
      puts "Выполнение сидов: #{File.basename(file)}"
      execute_sql_file(file)
    end
    
    true
  end

  def disconnect
    @connection.close if @connection.respond_to?(:close)
  end

  def execute_query(query)
    raise NotImplementedError, "Метод #{__method__} должен быть реализован в подклассе"
  end

  def execute_sql(sql)
    execute_query(sql)
  end

  # Универсальный метод для получения следующего ID
  def get_next_id
    result = execute_query("SELECT COALESCE(MAX(id), 0) + 1 as next_id FROM students")
    
    # Обработка результата для разных типов БД
    if result.any?
      row = result.first
      # Для MySQL (Mysql2::Result) и PostgreSQL (PG::Result)
      if row.is_a?(Hash)
        next_id = row['next_id']
      # Для Oracle (Array)
      elsif row.is_a?(Array)
        next_id = row[0]
      else
        next_id = row
      end
      
      next_id.to_i if next_id
    else
      1
    end
  rescue => e
    puts "Ошибка при получении следующего ID: #{e.message}"
    1
  end
   def execute_update(query)
    execute_query(query)
    return true
  rescue => e
    puts "Ошибка при выполнении UPDATE/INSERT/DELETE: #{e.message}"
    puts "Запрос: #{query}" if query
    return false
  end
end