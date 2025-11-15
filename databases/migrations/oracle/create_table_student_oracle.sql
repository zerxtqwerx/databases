CREATE TABLE student (
  id NUMBER GENERATED AS IDENTITY PRIMARY KEY,
  last_name VARCHAR2(100) NOT NULL,
  first_name VARCHAR2(100) NOT NULL,
  patronymic VARCHAR2(100),
  phone VARCHAR2(20),
  email VARCHAR2(100),
  git varchar(100),
  telegram varchar(20),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_student_last_name ON student(last_name);
CREATE INDEX idx_student_email ON student(email);

CREATE SEQUENCE students_seq START WITH 1 INCREMENT BY 1;
