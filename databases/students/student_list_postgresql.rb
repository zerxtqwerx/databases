require_relative '../connection/postgresql_controller'
require_relative 'student_list_db_base'

class StudentListPostgreSQL < StudentListDBBase
  def initialize
    super
    @adapter = PostgreSQLController.new(:postgresql)
    @logger.log("Инициализирован StudentListPostgreSQL", :info)
  end

  def get_student_by_id(id)
    @logger.log("Получение студента по ID: #{id}", :debug)

    sql = 'SELECT id, last_name, first_name, patronymic, phone, telegram, email, git 
           FROM students WHERE id = $1'
 
    results = @adapter.execute_query(sql, [id])
    
    if results.any?
      row = results.first
      student_hash = row_to_hash(row)
      Student.new(**student_hash)
    else
      @logger.log("Студент с ID #{id} не найден", :warn)
      nil
    end
  end

  def get_k_n_student_short_list(k, n)
    @logger.log("Получение списка студентов: #{k} элементов, начиная с #{n}", :debug)
  
    offset = (n - 1) * k
  
    sql = 'SELECT id, last_name, first_name, patronymic, git 
           FROM students 
           ORDER BY id 
           LIMIT $1 OFFSET $2'
    params = [k, offset]
    
    results = @adapter.execute_query(sql, params)
  
    students_short = results.map do |row|
      next if row.nil? || row.empty?
    
      id = row[0] || row['id']
      last_name = row[1] || row['last_name']
      first_name = row[2] || row['first_name']
      patronymic = row[3] || row['patronymic']
      git = row[4] || row['git']
    
      next if id.nil? || last_name.nil? || first_name.nil?
    
      initials_parts = [last_name, "#{first_name[0]}."]
      initials_parts << "#{patronymic[0]}." if patronymic && !patronymic.empty?
    
      StudentShort.new(
        id: id,
        initials: initials_parts.join(' '),
        git: git
      )
    end.compact
  
    DataListStudentShort.new(students_short)
  end

  def add_student(student)
    @logger.log("Добавление нового студента: #{student.last_name}", :info)
  
    phone = student.phone || ''
    email = student.email || ''
    telegram = student.telegram || ''
  
    sql = 'INSERT INTO students (last_name, first_name, patronymic, phone, telegram, email, git) 
           VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING id'
    
    params = [student.last_name, student.first_name, student.patronymic || '',
              phone, telegram, email, student.git || '']

    results = @adapter.execute_query(sql, params)
  
    if results.any?
      new_id = results.first[0].to_i
      @logger.log("Студент добавлен с ID: #{new_id}", :info)
      new_id
    else
      @logger.log("Ошибка при добавлении студента", :error)
      nil
    end
  end

  def replace_student_by_id(id, student)
    @logger.log("Замена студента с ID: #{id}", :info)

    sql = 'SELECT COUNT(*) FROM students WHERE id = $1'
    result = @adapter.execute_query(sql, [id])
    count_result = result.first[0]
  
    exists = count_result.to_i > 0

    unless exists
      @logger.log("Студент с ID #{id} не найден для замены", :warn)
      return false
    end

    phone = student.phone || ''
    email = student.email || ''
    telegram = student.telegram || ''

    sql = 'UPDATE students 
           SET last_name = $1, first_name = $2, patronymic = $3, 
               phone = $4, telegram = $5, email = $6, git = $7 
           WHERE id = $8'
  
    params = [
      student.last_name, 
      student.first_name, 
      student.patronymic || '',
      phone, 
      telegram, 
      email, 
      student.git || '', 
      id
    ]
  
    @adapter.execute_update(sql, params)
  end

  def delete_student_by_id(id)
    @logger.log("Удаление студента с ID: #{id}", :info)
    
    sql = 'DELETE FROM students WHERE id = $1'
    @adapter.execute_update(sql, [id])
  end
end