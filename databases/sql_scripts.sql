--для PostgreSQL--
create table Student(
id serial primary key,
last_name varchar(50),
first_name varchar(50),
patronymic varchar(50),
phone varchar(15),
telegram varchar(50),
email varchar(100),
git varchar(100)
);
CREATE INDEX idx_students_last_name ON student(last_name);
CREATE UNIQUE INDEX idx_students_phone ON student(phone) WHERE phone IS NOT NULL;
CREATE UNIQUE INDEX idx_students_email ON student(email) WHERE email IS NOT NULL;

--oracle--
create table Student(
id number generated as identity primary key,
last_name varchar(50),
first_name varchar(50),
patronymic varchar(50),
phone varchar(15),
telegram varchar(50),
email varchar(100),
git varchar(100)
);

--MySql--
CREATE DATABASE IF NOT EXISTS Student CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE Student;

CREATE TABLE IF NOT EXISTS student (
    id INT AUTO_INCREMENT PRIMARY KEY,
    last_name VARCHAR(50) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    patronymic VARCHAR(50),
    phone VARCHAR(20),
    telegram VARCHAR(50),
    email VARCHAR(100),
    git VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_students_last_name ON student(last_name);

SHOW TABLES;