require 'singleton'

class Logger
  include Singleton
  
  LOG_LEVELS = {
    debug: 0,
    info: 1,
    warn: 2,
    error: 3
  }

  def initialize
    @log_level = (ENV['LOG_LEVEL'] || 'info').to_sym
    @log_file = File.open('application.log', 'a')
    log("Логгер инициализирован с уровнем: #{@log_level}", :info)
  end

  def log(message, level = :info)
    return if LOG_LEVELS[level] < LOG_LEVELS[@log_level]
    
    timestamp = Time.now.strftime("%Y-%m-%d %H:%M:%S")
    log_entry = "[#{timestamp}] #{level.to_s.upcase}: #{message}\n"
    
    @log_file.write(log_entry)
    @log_file.flush
    
    puts log_entry
  end

  def debug(message)
    log(message, :debug)
  end

  def info(message)
    log(message, :info)
  end

  def warn(message)
    log(message, :warn)
  end

  def error(message)
    log(message, :error)
  end

  def close
    @log_file.close
  end
end