require_relative '../../student'
require_relative '../../student_short'
require_relative '../../data_list'
require_relative '../../data_list_student_short'
require_relative 'logger'

class StudentListDBBase
  def initialize
    @logger = Logger.instance
  end
  
  def disconnect
    @adapter.disconnect
  end

  # Абстрактные методы, которые должны быть реализованы в наследниках
  def get_student_by_id(id)
    raise NotImplementedError, "Метод #{__method__} должен быть реализован в наследниках"
  end

  def get_k_n_student_short_list(k, n)
    raise NotImplementedError, "Метод #{__method__} должен быть реализован в наследниках"
  end

  def add_student(student)
    raise NotImplementedError, "Метод #{__method__} должен быть реализован в наследниках"
  end

  def replace_student_by_id(id, student)
    raise NotImplementedError, "Метод #{__method__} должен быть реализован в наследниках"
  end

  def delete_student_by_id(id)
    raise NotImplementedError, "Метод #{__method__} должен быть реализован в наследниках"
  end

  # Общие методы, которые могут использоваться всеми наследниками
  def get_student_count
    @logger.log("Получение количества студентов", :debug)
    results = @adapter.execute_query('SELECT COUNT(*) as count FROM Student')
  
    if results.any?
      count_data = results.first
      count = if count_data.is_a?(Hash)
                count_data['count']
              else
                count_data[0]
              end.to_i
      count
    else
      0
    end
  end

   def get_next_id
    result = execute_query("SELECT COALESCE(MAX(id), 0) + 1 as next_id FROM student")
    if result.any? && result.first && result.first['next_id']
      result.first['next_id'].to_i
    else
      1
    end
  rescue => e
    puts "Ошибка при получении следующего ID: #{e.message}"
    1
  end

  def close
    @adapter.disconnect
  end

  def select_all
    results = @adapter.execute_query("SELECT * FROM student")
    results
  end

  protected

  # Общие вспомогательные методы для наследников
  def row_to_hash(row)
    if row.is_a?(Hash)
      {
        id: row['id'],
        last_name: row['last_name'],
        first_name: row['first_name'],
        patronymic: row['patronymic'],
        phone: row['phone'],
        telegram: row['telegram'],
        email: row['email'],
        git: row['git']
      }
    else
      {
        id: row[0],
        last_name: row[1],
        first_name: row[2],
        patronymic: row[3],
        phone: row[4],
        telegram: row[5],
        email: row[6],
        git: row[7]
      }
    end
  end

  def student_short_from_hash(hash)
    student = hash_to_student(hash)
    contact = student.contact ? student.send(student.contact) : nil
    
    StudentShort.new(
      id: student.id,
      initials: student.last_name_initials,
      git: student.git,
      contact: contact
    )
  end

  def hash_to_student(hash)
    Student.new(
      id: hash[:id] || hash['id'],
      last_name: hash[:last_name] || hash['last_name'],
      first_name: hash[:first_name] || hash['first_name'],
      patronymic: hash[:patronymic] || hash['patronymic'],
      phone: hash[:phone] || hash['phone'],
      telegram: hash[:telegram] || hash['telegram'],
      email: hash[:email] || hash['email'],
      git: hash[:git] || hash['git']
    )
  end
end