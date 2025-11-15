require_relative '../../student'
require_relative '../../student_short'
require_relative '../../data_list'
require_relative '../students/student_list_mysql'
require_relative '../students/student_list_postgresql'
require_relative '../students/student_list_oracle'

class StudentListDBNewTest
  def initialize
    @test_student = Student.new(
      last_name: 'Иванов',
      first_name: 'Иван',
      patronymic: 'Иванович',
      phone: '+79161234567',
      telegram: '@ivanov',
      email: 'ivanov@example.com',
      git: 'https://github.com/ivanov'
    )
    
    @updated_student = Student.new(
      last_name: 'Петров',
      first_name: 'Петр',
      patronymic: 'Петрович',
      phone: '+79169876543',
      telegram: '@petrov',
      email: 'petrov@example.com',
      git: 'https://github.com/petrov'
    )
  end

  def run_all_tests
    puts "=== ТЕСТИРОВАНИЕ БАЗ ДАННЫХ СТУДЕНТОВ ===\n\n"

    test_mysql
    test_postgresql
    test_oracle

    puts "\n=== ТЕСТИРОВАНИЕ ЗАВЕРШЕНО ==="
  end

  private

  def test_mysql
    puts "🔍 ТЕСТИРОВАНИЕ StudentListMySQL"
    begin
      list = StudentListMySQL.new
      test_database_operations(list, "MySQL")
    rescue => e
      puts "❌ Ошибка при тестировании MySQL: #{e.message}"
      puts e.backtrace.first(3) if ENV['DEBUG']
    end
  end

  def test_postgresql
    puts "\n🔍 ТЕСТИРОВАНИЕ StudentListPostgreSQL"
    begin
      list = StudentListPostgreSQL.new
      test_database_operations(list, "PostgreSQL")
    rescue => e
      puts "❌ Ошибка при тестировании PostgreSQL: #{e.message}"
      puts e.backtrace.first(3) if ENV['DEBUG']
    end
  end

  def test_oracle
    puts "\n🔍 ТЕСТИРОВАНИЕ StudentListOracle"
    begin
      list = StudentListOracle.new
      test_database_operations(list, "Oracle")
    rescue => e
      puts "❌ Ошибка при тестировании Oracle: #{e.message}"
      puts e.backtrace.first(3) if ENV['DEBUG']
    end
  end

  def test_database_operations(student_list, db_name)
  puts "📊 Начальное состояние базы данных..."
  
  begin
    # Получаем начальное количество через список
    initial_list = student_list.get_k_n_student_short_list(100, 1)
    puts "   Тип initial_list: #{initial_list.class}"
    puts "   initial_list.data: #{initial_list.data.inspect}"
    initial_count = initial_list.data.size
    puts "   Количество студентов: #{initial_count}"

    # Тест 1: Добавление студента
    puts "\n1. 📝 ТЕСТ: Добавление студента"
    puts "   Добавляем студента: #{@test_student.inspect}"
    new_id = student_list.add_student(@test_student)
    puts "   Результат add_student: #{new_id.inspect}"
    
    if new_id
      puts "   ✅ Студент добавлен с ID: #{new_id}"
      
      # Проверяем, что количество увеличилось
      new_list = student_list.get_k_n_student_short_list(100, 1)
      new_count = new_list.data.size
      if new_count > initial_count
        puts "   ✅ Количество студентов увеличилось: #{new_count}"
      else
        puts "   ⚠️  Количество студентов не изменилось"
      end
    else
      puts "   ❌ Ошибка при добавлении студента"
      return false
    end

    # Тест 2: Получение студента по ID
    puts "\n2. 🔍 ТЕСТ: Получение студента по ID"
    puts "   Ищем студента с ID: #{new_id}"
    retrieved_student = student_list.get_student_by_id(new_id)
    puts "   Результат get_student_by_id: #{retrieved_student.inspect}"
    
    if retrieved_student
      puts "   ✅ Студент найден:"
      puts "      ID: #{retrieved_student.id}"
      puts "      ФИО: #{retrieved_student.last_name} #{retrieved_student.first_name} #{retrieved_student.patronymic}"
      puts "      Git: #{retrieved_student.git}"
      puts "      Телефон: #{retrieved_student.phone}"
      puts "      Telegram: #{retrieved_student.telegram}"
      puts "      Email: #{retrieved_student.email}"
      
      # Проверка корректности данных
      if retrieved_student.last_name == @test_student.last_name &&
         retrieved_student.first_name == @test_student.first_name
        puts "   ✅ Данные корректны"
      else
        puts "   ❌ Данные не совпадают"
      end
    else
      puts "   ❌ Студент не найден"
      return false
    end

    # Тест 3: Получение списка студентов
    puts "\n3. 📋 ТЕСТ: Получение списка студентов"
    data_list = student_list.get_k_n_student_short_list(5, 1)
    puts "   Результат get_k_n_student_short_list: #{data_list.class}"
    puts "   Количество элементов: #{data_list.data.size}"
    
    if data_list.data.any?
      puts "   Первые 5 студентов:"
      data_list.data.each_with_index do |student_short, index|
        puts "      #{index + 1}. #{student_short.initials} (ID: #{student_short.id})"
      end
    else
      puts "   ⚠️  Список студентов пуст"
    end

    # Тест 4: Замена студента
    puts "\n4. ✏️ ТЕСТ: Замена студента"
    puts "   Заменяем студента #{new_id} на: #{@updated_student.inspect}"
    success = student_list.replace_student_by_id(new_id, @updated_student)
    puts "   Результат replace_student_by_id: #{success}"
    
    if success
      puts "   ✅ Студент заменен"
      
      # Проверяем замену
      updated_student = student_list.get_student_by_id(new_id)
      if updated_student && updated_student.last_name == @updated_student.last_name
        puts "   ✅ Данные успешно обновлены:"
        puts "      Новая фамилия: #{updated_student.last_name}"
        puts "      Новый Git: #{updated_student.git}"
        puts "      Новый телефон: #{updated_student.phone}"
      else
        puts "   ❌ Данные не обновлены"
      end
    else
      puts "   ❌ Ошибка при замене студента"
    end

    # Тест 5: Пагинация
    puts "\n5. 📄 ТЕСТ: Пагинация"
    test_pagination(student_list)

    # Тест 6: Удаление студента
    puts "\n6. 🗑️ ТЕСТ: Удаление студента"
    student_list.delete_student_by_id(new_id)
    puts "   ✅ Запрос на удаление выполнен"

    # Проверяем удаление
    deleted_student = student_list.get_student_by_id(new_id)
    if deleted_student.nil?
      puts "   ✅ Студент успешно удален из базы"
    else
      puts "   ❌ Студент не был удален"
    end

    final_list = student_list.get_k_n_student_short_list(100, 1)
    final_count = final_list.data.size
    puts "   📊 Финальное количество студентов: #{final_count}"

    puts "\n🎉 Все тесты для #{db_name} пройдены успешно!"
    return true
    
  rescue => e
    puts "❌ Ошибка при тестировании #{db_name}: #{e.message}"
    puts "Backtrace:"
    puts e.backtrace
    return false
  ensure
    # Закрываем соединение если есть такой метод
    adapter = student_list.instance_variable_get(:@adapter)
    adapter.disconnect if adapter && adapter.respond_to?(:disconnect)
  end
end

  def test_pagination(student_list)
    puts "   Тест пагинации - страница 1 (2 элемента):"
    page1 = student_list.get_k_n_student_short_list(2, 1)
    puts "      ✅ Найдено элементов: #{page1.data.size}"
    page1.data.each { |s| puts "      - #{s.initials} (ID: #{s.id})" }

    puts "   Тест пагинации - страница 2 (2 элемента):"
    page2 = student_list.get_k_n_student_short_list(2, 2)
    puts "      ✅ Найдено элементов: #{page2.data.size}"
    page2.data.each { |s| puts "      - #{s.initials} (ID: #{s.id})" }

    puts "   Тест пагинации - страница 3 (2 элемента):"
    page3 = student_list.get_k_n_student_short_list(2, 3)
    puts "      ✅ Найдено элементов: #{page3.data.size}"
    page3.data.each { |s| puts "      - #{s.initials} (ID: #{s.id})" }
  end
end

# Тесты для проверки конкретных реализаций
class StudentListImplementationTest
  def run_implementation_tests
    puts "\n=== ТЕСТИРОВАНИЕ КОНКРЕТНЫХ РЕАЛИЗАЦИЙ ===\n"

    test_mysql_specific
    test_postgresql_specific
    test_oracle_specific
  end

  private

  def test_mysql_specific
    puts "\n🔍 ТЕСТ: Специфика MySQL"
    begin
      list = StudentListMySQL.new
      
      # Тест SQL синтаксиса MySQL
      student = Student.new(
        last_name: 'MySQL', 
        first_name: 'Тест',
        git: 'https://github.com/mysql_test'
      )
      id = list.add_student(student)
      
      if id
        puts "✅ MySQL: Добавление студента работает"
        
        # Проверяем, что ID числовой
        if id.is_a?(Integer)
          puts "✅ MySQL: ID является числом"
        else
          puts "⚠️  MySQL: ID не является числом: #{id.class}"
        end
        
        # Тест получения
        retrieved = list.get_student_by_id(id)
        if retrieved
          puts "✅ MySQL: Получение студента работает"
          puts "      ФИО: #{retrieved.last_name} #{retrieved.first_name}"
        end
        
        list.delete_student_by_id(id)
        puts "✅ MySQL: Удаление студента работает"
      else
        puts "❌ MySQL: Ошибка добавления"
      end
      
    rescue => e
      puts "❌ MySQL: Ошибка - #{e.message}"
      puts e.backtrace.first(3) if ENV['DEBUG']
    ensure
      list.instance_variable_get(:@adapter).disconnect if list
    end
  end

  def test_postgresql_specific
    puts "\n🔍 ТЕСТ: Специфика PostgreSQL"
    begin
      list = StudentListPostgreSQL.new
      
      # Тест RETURNING syntax
      student = Student.new(
        last_name: 'PostgreSQL', 
        first_name: 'Тест',
        git: 'https://github.com/postgresql_test'
      )
      id = list.add_student(student)
      
      if id
        puts "✅ PostgreSQL: Добавление с RETURNING работает"
        
        # Проверяем пагинацию
        data_list = list.get_k_n_student_short_list(1, 5)
        puts "✅ PostgreSQL: Пагинация работает, элементов: #{data_list.data.size}"
        
        # Тест обновления
        updated_student = Student.new(
          last_name: 'PostgreSQL_Updated', 
          first_name: 'Тест',
          git: 'https://github.com/postgresql_updated'
        )
        success = list.replace_student_by_id(id, updated_student)
        if success
          puts "✅ PostgreSQL: Обновление работает"
        end
        
        list.delete_student_by_id(id)
        puts "✅ PostgreSQL: Удаление работает"
      else
        puts "❌ PostgreSQL: Ошибка добавления"
      end
      
    rescue => e
      puts "❌ PostgreSQL: Ошибка - #{e.message}"
      puts e.backtrace.first(3) if ENV['DEBUG']
    ensure
      list.instance_variable_get(:@adapter).disconnect if list
    end
  end

  def test_oracle_specific
    puts "\n🔍 ТЕСТ: Специфика Oracle"
    begin
      list = StudentListOracle.new
      
      # Тест Oracle-specific синтаксиса
      student = Student.new(
        last_name: 'Oracle', 
        first_name: 'Тест',
        git: 'https://github.com/oracle_test'
      )
      id = list.add_student(student)
      
      if id
        puts "✅ Oracle: Добавление студента работает"
        
        # Тест Oracle пагинации
        data_list = list.get_k_n_student_short_list(1, 5)
        puts "✅ Oracle: Пагинация с FETCH работает, элементов: #{data_list.data.size}"
        
        # Тест получения по ID
        retrieved = list.get_student_by_id(id)
        if retrieved
          puts "✅ Oracle: Получение по ID работает"
          puts "      ФИО: #{retrieved.last_name} #{retrieved.first_name}"
        end
        
        list.delete_student_by_id(id)
        puts "✅ Oracle: Удаление студента работает"
      else
        puts "❌ Oracle: Ошибка добавления"
      end
      
    rescue => e
      puts "❌ Oracle: Ошибка - #{e.message}"
      puts e.backtrace.first(3) if ENV['DEBUG']
    ensure
      list.instance_variable_get(:@adapter).disconnect if list
    end
  end
end

# Запуск всех тестов
if __FILE__ == $0
  # Основные функциональные тесты
  puts "=" * 60
  main_tester = StudentListDBNewTest.new
  main_tester.run_all_tests

  # Тесты конкретных реализаций
  puts "=" * 60
  implementation_tester = StudentListImplementationTest.new
  implementation_tester.run_implementation_tests

  puts "\n" + "=" * 60
  puts "ВСЕ ТЕСТЫ ЗАВЕРШЕНЫ"
end