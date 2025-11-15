require "databases/version"

module Databases
  class Error < StandardError; end

  autoload :DatabaseController, 'databases/connection/database_controller'
  autoload :MySQLController, 'databases/connection/mysql_controller'
  autoload :PostgreSQLController, 'databases/connection/postgresql_controller'
  autoload :OracleController, 'databases/connection/oracle_controller'
  
  autoload :StudentListDBBase, 'databases/students/student_list_db_base'
  autoload :StudentListMySQL, 'databases/students/student_list_mysql'
  autoload :StudentListPostgreSQL, 'databases/students/student_list_postgresql'
  autoload :StudentListOracle, 'databases/students/student_list_oracle'
end