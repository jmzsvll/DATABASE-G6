-- PULSE database setup (tables + sample data).
-- Safe to run more than once.

CREATE TABLE IF NOT EXISTS student (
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

CREATE TABLE IF NOT EXISTS category (
 category_id INT NOT NULL AUTO_INCREMENT,
 category_name VARCHAR(50) NOT NULL,
 PRIMARY KEY (category_id),
 UNIQUE KEY uq_category_name (category_name),
 CONSTRAINT chk_category_name
    CHECK(CHAR_LENGTH(TRIM(category_name)) > 0)
) ENGINE=INNODB AUTO_INCREMENT=200001;

CREATE TABLE IF NOT EXISTS official (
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

CREATE TABLE IF NOT EXISTS concern (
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

CREATE TABLE IF NOT EXISTS assignment (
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

CREATE TABLE IF NOT EXISTS response (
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

INSERT IGNORE INTO student (student_id, first_name, last_name, school_email, program, year_level)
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

INSERT IGNORE INTO category (category_id, category_name)
VALUES
(200001,'Classrooms and Offices'),
(200002,'Restrooms and Sanitation'),
(200003,'Laboratories and ICT'),
(200004,'Library and Learning Spaces'),
(200005,'Gym, Grounds and Safety');

INSERT IGNORE INTO official (official_id, title, first_name, last_name, school_email, position)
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

INSERT IGNORE INTO concern (concern_id, student_id, category_id, description, status, date_submitted)
VALUES
(400001,100001,200002,'The comfort room (CR) on the 2nd floor of the CITC building is dirty and the toilet is clogged.','Resolved','2026-09-01'),
(400002,100002,200001,'Leaking ceiling in a CITC classroom during rain; water drips onto the chairs.','Resolved','2026-09-03'),
(400003,100003,200001,'The air conditioning unit in a classroom is dirty and blows out a foul smell.','Resolved','2026-09-07'),
(400004,100004,200002,'No running water in the restroom of the Civil Engineering building.','Pending','2026-09-10'),
(400005,100005,200001,'Several armchairs are broken and damaged in a College of Engineering and Architecture classroom.','In Progress','2026-09-14'),
(400006,100006,200002,'Broken door lock in a comfort room of the CSM building.','Resolved','2026-09-16'),
(400007,100007,200003,'Very weak Wi-Fi signal in the Food Technology laboratory.','Resolved','2026-09-21'),
(400008,100008,200005,'The roof of the gym leaks during rain, making the court floor wet and slippery.','Pending','2026-09-24'),
(400009,100009,200003,'ASSUMED: The exhaust fan in the Chemistry laboratory is not working.','In Progress','2026-09-28'),
(400010,100010,200004,'ASSUMED: The projector and air conditioning in the library AVR are not working properly.','Resolved','2026-10-02');

INSERT IGNORE INTO assignment (assignment_id, concern_id, official_id, date_assigned)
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

INSERT IGNORE INTO response (response_id, assignment_id, response_message, response_date)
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

-- Login accounts (passwords are stored hashed; separate from the six PULSE tables)
CREATE TABLE IF NOT EXISTS account (
  school_email VARCHAR(100) NOT NULL,
  role VARCHAR(10) NOT NULL,
  password_hash VARCHAR(200) NOT NULL,
  PRIMARY KEY (school_email),
  CONSTRAINT chk_account_role CHECK (role IN ('student','official'))
) ENGINE=INNODB;
