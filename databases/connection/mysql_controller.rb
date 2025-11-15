require 'yaml'
require 'mysql2'
require_relative 'database_controller'  

class MySQLController < DatabaseController  
  def establish_connection(config)
    Mysql2::Client.new(
      host: config['host'] || 'localhost',
      port: config['port'] || 3306,
      database: config['database'] || 'Student',
      username: config['username'] || 'root',
      password: config['password'] || '',
      
      encoding: config['encoding'] || 'utf8mb4',
      charset: config['charset'] || 'utf8mb4',
      collation: config['collation'] || 'utf8mb4_unicode_ci',

      reconnect: config['reconnect'] || true,
      connect_timeout: config['connect_timeout'] || 10,
      read_timeout: config['read_timeout'] || 30,
      write_timeout: config['write_timeout'] || 30,
      
      ssl_mode: config['ssl_mode'] || :disabled,

      flags: config['flags'] || Mysql2::Client::FOUND_ROWS,

      local_infile: config['local_infile'] || false,
      secure_auth: config['secure_auth'] || true,
      default_file: config['default_file'], 
      default_group: config['default_group'] 
    )
  rescue Mysql2::Error => e
    puts "Ошибка подключения к MySQL: #{e.message}"
    raise
  end

  def execute_query(query)
    @connection.query(query)
  end

  def disconnect
    @connection.close
  end
end