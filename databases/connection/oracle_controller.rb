require 'yaml'
require 'oci8'
require_relative 'database_controller'  

class OracleController < DatabaseController  
  def establish_connection(config)
    username = config['username'] || 'system'
    password = config['password'] || '123'
    host = config['host'] || 'localhost'
    port = config['port'] || 1521
    database = config['database'] || 'XEPDB1'
    
    conn_string = "#{host}:#{port}/#{database}"
    
    privilege = nil
    if config['privilege'] == 'SYSDBA' || username.to_s.upcase == 'SYS'
      privilege = :SYSDBA
    end
    
    connection = if privilege
                   OCI8.new(username, password, conn_string, privilege)
                 else
                   OCI8.new(username, password, conn_string)
                 end
    
    # Простая проверка подключения
    connection.exec("SELECT 1 FROM dual") { |r| }
    
    puts "Успешное подключение к Oracle: #{conn_string}"
    connection
    
  rescue OCIError => e
    puts "Ошибка подключения к Oracle: #{e.message}"
    raise
  end

  def execute_query(query)
    query = query.to_s.strip
    return if query.empty?
    
    puts "Выполняем запрос: #{query[0..100]}..." if query.length > 100
    
    begin
      if query.upcase.start_with?('SELECT')
        result = []
        @connection.exec(query) do |row|
          result << row
        end
        result
      else
        # Для не-SELECT запросов
        @connection.exec(query)
        [{ "affected_rows" => 1 }]
      end
    rescue OCIError => e
      puts "Ошибка выполнения запроса: #{e.message}"
      puts "Запрос: #{query}"
      raise
    end
  end

  def disconnect
    @connection.logoff if @connection
  end
end