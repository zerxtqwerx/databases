require_relative '../connection/oracle_controller'
require_relative 'student_list_db_base'

class StudentListOracle < StudentListDBBase
  def initialize
    super
    @adapter = OracleController.new(:oracle)
    @logger.log("Инициализирован StudentListOracle", :info)
  end

  def get_student_by_id(id)
    @logger.log("Получение студента по ID: #{id}", :debug)

    sql = 'SELECT id, last_name, first_name, patronymic, phone, telegram, email, git 
           FROM students WHERE id = :1'
 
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
           OFFSET :1 ROWS FETCH NEXT :2 ROWS ONLY'
    params = [offset, k]
    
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
  
    new_id = @adapter.get_next_id
  
    phone = student.phone || ''
    email = student.email || ''
    telegram = student.telegram || ''
  
    sql = 'INSERT INTO students (id, last_name, first_name, patronymic, phone, telegram, email, git) 
           VALUES (:1, :2, :3, :4, :5, :6, :7, :8)'
    
    params = [new_id, student.last_name, student.first_name, student.patronymic || '',
              phone, telegram, email, student.git || '']

    success = @adapter.execute_update(sql, params)
  
    if success
      @logger.log("Студент добавлен с ID: #{new_id}", :info)
      new_id
    else
      @logger.log("Ошибка при добавлении студента", :error)
      nil
    end
  end

  def replace_student_by_id(id, student)
    @logger.log("Замена студента с ID: #{id}", :info)

    sql = 'SELECT COUNT(*) FROM students WHERE id = :1'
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
           SET last_name = :1, first_name = :2, patronymic = :3, 
               phone = :4, telegram = :5, email = :6, git = :7 
           WHERE id = :8'
  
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
    
    sql = 'DELETE FROM students WHERE id = :1'
    @adapter.execute_update(sql, [id])
  end
end