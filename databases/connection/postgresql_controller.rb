require 'pg'
require_relative 'database_controller' 

class PostgreSQLController < DatabaseController 
  def establish_connection(config)
    PG.connect(
      host: config['host'] || 'localhost',
      port: config['port'] || 5432,
      dbname: config['database'] || 'student',
      user: config['username'] || 'postgres',
      password: config['password'] || '',
      connect_timeout: config['connect_timeout'] || 10
    )
  rescue PG::Error => e
    puts "Ошибка подключения к PostgreSQL: #{e.message}"
    raise
  end

  def execute_query(query)
    @connection.exec(query)
  end

  def disconnect
    @connection.close if @connection
  end
end