CREATE TABLE IF NOT EXISTS student (
  id INT AUTO_INCREMENT PRIMARY KEY,
  last_name VARCHAR(100) NOT NULL,
  first_name VARCHAR(100) NOT NULL,
  patronymic VARCHAR(100),
  phone VARCHAR(20),
  email VARCHAR(100),
  git varchar(100),
  telegram varchar(20),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_student_last_name ON student(last_name);
CREATE INDEX idx_student_email ON student(email);
