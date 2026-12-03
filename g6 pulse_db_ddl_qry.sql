SELECT VERSION(); -- mysql version 
SHOW DATABASES; -- show all databases
CREATE DATABASE pulse_it2r3; -- create database name: pulse_it2r3

USE pulse_it2r3; -- points to the pulse database / select database
SELECT DATABASE(); -- current selected database

SHOW TABLES; -- show all tables of the selected database

-- Create tables
-- Table creation order: student, category, official, concern, assignment, response.

-- Create Table Student
CREATE TABLE student (
 student_id INT NOT NULL AUTO_INCREMENT,
 first_name VARCHAR(50) NOT NULL,
 last_name VARCHAR(50) NOT NULL,
 school_email VARCHAR(100) NOT NULL,
 program VARCHAR(100) NOT NULL,
 year_level VARCHAR(20) NOT NULL,
 PRIMARY KEY (student_id),
 UNIQUE KEY uq_student_email (school_email),
 CONSTRAINT chk_student_first_name
    CHECK(CHAR_LENGTH(TRIM(first_name)) > 0),
 CONSTRAINT chk_student_last_name
    CHECK(CHAR_LENGTH(TRIM(last_name)) > 0),
 CONSTRAINT chk_student_program
    CHECK(CHAR_LENGTH(TRIM(program)) > 0),
 CONSTRAINT chk_student_year
    CHECK(CHAR_LENGTH(TRIM(year_level)) > 0)
) ENGINE=INNODB AUTO_INCREMENT=100001;

DESCRIBE student;
SHOW CREATE TABLE student;
SELECT * FROM student;

-- Create Table Category
CREATE TABLE category (
 category_id INT NOT INT NOT NULL AUTO_INCREMENT,
 category_name VARCHAR(50) NOT NULL,
 PRIMARY KEY (category_id),
 UNIQUE KEY uq_category_name (category_name),
 CONSTRAINT chk_category_name
    CHECK(CHAR_LENGTH(TRIM(category_name)) > 0)
) ENGINE=INNODB AUTO_INCREMENT=200001;

DESCRIBE category;
SHOW CREATE TABLE category;
SHOW TABLES;
SELECT * FROM category;

-- Create Table Official
CREATE TABLE official (
 official_id INT NOT NULL AUTO_INCREMENT,
 title VARCHAR(20) DEFAULT NULL,
 first_name VARCHAR(50) NOT NULL,
 last_name VARCHAR(50) NOT NULL,
 school_email VARCHAR(100) NOT NULL,
 position VARCHAR(100) NOT NULL,
 PRIMARY KEY (official_id),
 UNIQUE KEY uq_official_email (school_email),
 CONSTRAINT chk_official_first_name
    CHECK(CHAR_LENGTH(TRIM(first_name)) > 0),
 CONSTRAINT chk_official_last_name
    CHECK(CHAR_LENGTH(TRIM(last_name)) > 0),
 CONSTRAINT chk_official_position
    CHECK(CHAR_LENGTH(TRIM(position)) > 0)
) ENGINE=INNODB AUTO_INCREMENT=300001;

DESCRIBE official;
SHOW CREATE TABLE official;
SHOW TABLES;
SELECT * FROM official;

-- Create Table Concern
CREATE TABLE concern (
 concern_id INT NOT NULL AUTO_INCREMENT,
 student_id INT NOT NULL,
 category_id INT NOT NULL,
 description VARCHAR(2000) NOT NULL,
 status VARCHAR(30) NOT NULL DEFAULT 'Pending',
 date_submitted DATE NOT NULL DEFAULT (CURRENT_DATE),
 PRIMARY KEY (concern_id),
 CONSTRAINT chk_concern_description
    CHECK (CHAR_LENGTH(TRIM(description)) > 0),
 CONSTRAINT chk_concern_status
    CHECK (status IN ('Pending','In Progress','Resolved')),
 CONSTRAINT fk_concern_student FOREIGN KEY (student_id)
    REFERENCES student(student_id) ON DELETE RESTRICT,
 CONSTRAINT fk_concern_category FOREIGN KEY (category_id)
    REFERENCES category(category_id) ON DELETE RESTRICT
) ENGINE=INNODB AUTO_INCREMENT=400001;

DESCRIBE concern;
SHOW CREATE TABLE concern;
SHOW TABLES;
SELECT * FROM concern;

-- Create Table Assignment
CREATE TABLE assignment (
 assignment_id INT NOT NULL AUTO_INCREMENT,
 concern_id INT NOT NULL,
 official_id INT NOT NULL,
 date_assigned DATE NOT NULL,
 PRIMARY KEY (assignment_id),
 CONSTRAINT fk_assignment_concern FOREIGN KEY (concern_id)
    REFERENCES concern(concern_id) ON DELETE RESTRICT,
 CONSTRAINT fk_assignment_official FOREIGN KEY (official_id)
    REFERENCES official(official_id) ON DELETE RESTRICT
) ENGINE=INNODB AUTO_INCREMENT=500001;

DESCRIBE assignment;
SHOW CREATE TABLE assignment;
SHOW TABLES;
SELECT * FROM assignment;

-- Create Table Response
CREATE TABLE response (
 response_id INT NOT NULL AUTO_INCREMENT,
 assignment_id INT NOT NULL,
 response_message VARCHAR(2000) NOT NULL,
 response_date DATE NOT NULL,
 PRIMARY KEY (response_id),
 CONSTRAINT chk_response_message
    CHECK (CHAR_LENGTH(TRIM(response_message)) > 0),
 CONSTRAINT fk_response_assignment FOREIGN KEY (assignment_id)
    REFERENCES assignment(assignment_id) ON DELETE RESTRICT
) ENGINE=INNODB AUTO_INCREMENT=600001;

DESCRIBE response;
SHOW CREATE TABLE response;
SHOW TABLES;
SELECT * FROM response;

-- Verify tables and columns
SHOW TABLES;
SELECT TABLE_NAME, COLUMN_NAME, data_type, is_nullable,
 column_default, column_key, extra
FROM information_schema.columns
WHERE table_schema = 'pulse_it2r3'
ORDER BY TABLE_NAME, ordinal_position;

-- Insert Student
INSERT INTO student (student_id, first_name, last_name, school_email, program, year_level)
VALUES
(100001,'Maria','Santos','maria.santos@ustp.edu.ph','BS Information Technology','1st Year'),
(100002,'Juan','Dela Cruz','juan.delacruz@ustp.edu.ph','BS Computer Science','2nd Year'),
(100003,'Angela','Reyes','angela.reyes@ustp.edu.ph','BS Data Science','3rd Year'),
(100004,'Mark','Villanueva','mark.villanueva@ustp.edu.ph','BS Civil Engineering','4th Year'),
(100005,'Sofia','Garcia','sofia.garcia@ustp.edu.ph','BS Electronics Engineering','2nd Year'),
(100006,'Carlo','Mendoza','carlo.mendoza@ustp.edu.ph','BS Mechanical Engineering','1st Year'),
(100007,'Bianca','Flores','bianca.flores@ustp.edu.ph','BS Food Technology','3rd Year'),
(100008,'Daniel','Ramos','daniel.ramos@ustp.edu.ph','BS Electrical Engineering','4th Year'),
(100009,'Patricia','Cruz','patricia.cruz@ustp.edu.ph','BS Chemistry','2nd Year'),
(100010,'Joshua','Navarro','joshua.navarro@ustp.edu.ph','BS Computer Engineering','1st Year');

SELECT * FROM student;

-- Insert Category
INSERT INTO category (category_id, category_name)
VALUES
(200001,'Classrooms and Offices'),
(200002,'Restrooms and Sanitation'),
(200003,'Laboratories and ICT'),
(200004,'Library and Learning Spaces'),
(200005,'Gym, Grounds and Safety');

SELECT * FROM category;

-- Insert Official
INSERT INTO official (official_id, title, first_name, last_name, school_email, position)
VALUES
(300001,'Dr.','Ramon','Aguilar','ramon.aguilar@ustp.edu.ph','Dean, College of Information Technology and Computing'),
(300002,'Engr.','Victor','Salazar','victor.salazar@ustp.edu.ph','Dean, College of Engineering and Architecture'),
(300003,'Dr.','Helen','Francisco','helen.francisco@ustp.edu.ph','Director, Student Affairs'),
(300004,'Engr.','Roberto','Villaflor','roberto.villaflor@ustp.edu.ph','Head, Physical Plant and Facilities Office'),
(300005,'Mr.','Kevin','Abella','kevin.abella@ustp.edu.ph','Director, ICT Services'),
(300006,'Mr.','Anton','Lim','anton.lim@ustp.edu.ph','Head Librarian'),
(300007,'Ms.','Imelda','Ocampo','imelda.ocampo@ustp.edu.ph','Supervisor, Janitorial and Grounds Services'),
(300008,'Mr.','Rodel','Pacheco','rodel.pacheco@ustp.edu.ph','Electrician, Maintenance Unit'),
(300009,'Dr.','Noel','Estrada','noel.estrada@ustp.edu.ph','Dean, College of Science and Mathematics'),
(300010,'Ms.','Carmela','Yu','carmela.yu@ustp.edu.ph','Campus Safety and Sanitation Officer');

SELECT * FROM official;

-- Insert Concern
INSERT INTO concern (concern_id, student_id, category_id, description, status, date_submitted)
VALUES
(400001,100001,200002,'The comfort room (CR) on the 2nd floor of the CITC building is dirty and the toilet is clogged.','Resolved','2026-09-01'),
(400002,100002,200001,'Leaking ceiling in a CITC classroom during rain; water drips onto the chairs.','Resolved','2026-09-03'),
(400003,100003,200001,'The air conditioning unit in a classroom is dirty and blows out a foul smell.','Resolved','2026-09-07'),
(400004,100004,200002,'No running water in the restroom of the Civil Engineering building.','Pending','2026-09-10'),
(400005,100005,200001,'Several armchairs are broken and damaged in a College of Engineering and Architecture classroom.','In Progress','2026-09-14'),
(400006,100006,200002,'Broken door lock in a comfort room of the CSM building.','Resolved','2026-09-16'),
(400007,100007,200003,'Very weak Wi-Fi signal in the Food Technology laboratory.','Resolved','2026-09-21'),
(400008,100008,200005,'The roof of the gym leaks during rain, making the court floor wet and slippery.','Pending','2026-09-24'),
(400009,100009,200003,'The exhaust fan in the Chemistry laboratory is not working.','In Progress','2026-09-28'),
(400010,100010,200004,'The projector and air conditioning in the library AVR are not working properly.','Resolved','2026-10-02');

SELECT * FROM concern;

-- Insert Assignment
INSERT INTO assignment (assignment_id, concern_id, official_id, date_assigned)
VALUES
(500001,400001,300007,'2026-09-01'),
(500002,400002,300004,'2026-09-03'),
(500003,400003,300007,'2026-09-07'),
(500004,400004,300004,'2026-09-10'),
(500005,400005,300004,'2026-09-14'),
(500006,400006,300004,'2026-09-16'),
(500007,400007,300005,'2026-09-21'),
(500008,400008,300004,'2026-09-24'),
(500009,400009,300009,'2026-09-28'),
(500010,400010,300006,'2026-10-02');

SELECT * FROM assignment;

-- Insert Response
INSERT INTO response (response_id, assignment_id, response_message, response_date)
VALUES
(600001,500001,'Janitorial staff unclogged and cleaned the CR.','2026-09-02'),
(600002,500002,'The roof was inspected and waterproofing repair is scheduled.','2026-09-04'),
(600003,500003,'The AC filters were cleaned and the unit was serviced.','2026-09-08'),
(600004,500002,'Waterproofing is complete. Please report again if the leak returns.','2026-09-12'),
(600005,500005,'The damaged armchairs were inspected and replacement chairs were requested.','2026-09-15'),
(600006,500006,'The door lock was replaced.','2026-09-17'),
(600007,500005,'Replacement chairs are being prepared for delivery.','2026-09-20'),
(600008,500007,'The access point was reset and the signal has improved.','2026-09-22'),
(600009,500009,'Exhaust fan repair was requested. Lab use is limited until it is fixed.','2026-09-29'),
(600010,500010,'The projector was replaced with a spare unit and the AVR air conditioning was checked.','2026-10-03');

SELECT * FROM response;

-- Test constraints (run ONE at a time, each should fail)
INSERT INTO category (category_id,category_name) VALUES (200001,'Other');
INSERT INTO category (category_name) VALUES ('Classrooms and Offices');
INSERT INTO student (first_name,last_name,school_email,program,year_level)
VALUES ('Test','Student','maria.santos@ustp.edu.ph','BS Information Technology','1st Year');
INSERT INTO category (category_name) VALUES (NULL);
INSERT INTO concern (student_id,category_id,description)
VALUES (100001,200001,'   ');
INSERT INTO concern (student_id,category_id,description,status)
VALUES (100001,200001,'Test concern','Closed');
INSERT INTO concern (student_id,category_id,description)
VALUES (999999,200001,'Test concern');
INSERT INTO response (assignment_id,response_message,response_date)
VALUES (999999,'Test response','2026-10-10');

-- Test a default
INSERT INTO concern (student_id,category_id,description)
VALUES (100001,200004,'Test default values.');

SELECT * FROM concern;
DELETE FROM concern WHERE description = 'Test default values.';

-- Alter Table
ALTER TABLE official ADD COLUMN `contact_no` VARCHAR(20) NULL;
DESCRIBE official;
SHOW CREATE TABLE official;
SELECT * FROM official;

ALTER TABLE official MODIFY COLUMN contact_no VARCHAR(30) NULL;
ALTER TABLE official RENAME COLUMN `contact_no` TO phone_no;
SELECT * FROM official;

ALTER TABLE concern ADD CONSTRAINT chk_description_length
    CHECK (CHAR_LENGTH(description) <= 2000);
ALTER TABLE concern DROP CHECK chk_description_length;

ALTER TABLE official DROP COLUMN phone_no;
DESCRIBE official;

-- Attempt to delete a referenced parent record
DELETE FROM student WHERE student_id=100001;

-- Attempt to drop a referenced parent table
DROP TABLE student;

-- Create a disposable table
CREATE TABLE ddl_practice (
 id INT AUTO_INCREMENT PRIMARY KEY,
 remarks VARCHAR(100)
);

INSERT INTO ddl_practice (remarks) VALUES ('First'),('Second');
RENAME TABLE ddl_practice TO ddl_experiment;
SHOW TABLES;
SELECT * FROM ddl_experiment;
TRUNCATE TABLE ddl_experiment;
SELECT COUNT(*) FROM ddl_experiment;
INSERT INTO ddl_experiment (remarks) VALUES ('First'),('Second');
DROP TABLE ddl_experiment;
SHOW TABLES;

SELECT @@sql_mode;

CREATE TABLE ddl_unique_test (
 id INT PRIMARY KEY, CODE VARCHAR(20)
);

INSERT INTO ddl_unique_test VALUES (1,'ABC'),(2,'ABC');
SELECT * FROM ddl_unique_test;

ALTER TABLE ddl_unique_test
 ADD CONSTRAINT uq_test_code UNIQUE (CODE);

DROP TABLE ddl_unique_test;

-- PULSE queries
-- Full trail of each concern
SELECT c.concern_id, s.first_name AS student_first_name, s.last_name AS student_last_name,
 cat.category_name, c.status,
 o.first_name AS official_first_name, o.last_name AS official_last_name,
 a.date_assigned, r.response_message, r.response_date
FROM concern c
JOIN student s ON s.student_id = c.student_id
JOIN category cat ON cat.category_id = c.category_id
JOIN assignment a ON a.concern_id = c.concern_id
JOIN official o ON o.official_id = a.official_id
LEFT JOIN response r ON r.assignment_id = a.assignment_id
ORDER BY c.concern_id, r.response_date;

-- Number of concerns per status
SELECT status, COUNT(*) AS total FROM concern GROUP BY status;

-- Number of concerns per category
SELECT cat.category_name, COUNT(*) AS total
FROM concern c
JOIN category cat ON cat.category_id = c.category_id
GROUP BY cat.category_name;

-- Assigned concerns with no response yet
SELECT c.concern_id, c.description, c.status
FROM concern c
JOIN assignment a ON a.concern_id = c.concern_id
LEFT JOIN response r ON r.assignment_id = a.assignment_id
WHERE r.response_id IS NULL;

-- Resolved concerns with no response
SELECT c.concern_id, c.status
FROM concern c
WHERE c.status = 'Resolved'
 AND NOT EXISTS (
  SELECT 1 FROM assignment a
  JOIN response r ON r.assignment_id = a.assignment_id
  WHERE a.concern_id = c.concern_id
 );

-- Final verification
USE pulse_it2r3;
SHOW TABLES;
SHOW CREATE TABLE student;
SHOW CREATE TABLE category;
SHOW CREATE TABLE official;
SHOW CREATE TABLE concern;
SHOW CREATE TABLE assignment;
SHOW CREATE TABLE response;

SELECT TABLE_NAME,COLUMN_NAME,referenced_table_name,
 referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema='pulse_it2r3'
 AND referenced_table_name IS NOT NULL
ORDER BY TABLE_NAME,COLUMN_NAME;

SELECT tc.table_name,tc.constraint_name,cc.check_clause
FROM information_schema.table_constraints AS tc
JOIN information_schema.check_constraints AS cc
 ON tc.constraint_schema=cc.constraint_schema
 AND tc.constraint_name=cc.constraint_name
WHERE tc.table_schema='pulse_it2r3'
 AND tc.constraint_type='CHECK'
ORDER BY tc.table_name,tc.constraint_name;

SELECT * FROM student;
SELECT * FROM category;
SELECT * FROM official;
SELECT * FROM concern;
SELECT * FROM assignment;
SELECT * FROM response;
