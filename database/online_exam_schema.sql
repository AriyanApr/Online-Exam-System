-- =====================================================
-- Online Exam System - MySQL schema (mapped from ER)
-- =====================================================

CREATE DATABASE IF NOT EXISTS online_exam
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE online_exam;

-- -----------------------------------------------------
-- USERS  (FR-01, FR-02)
-- -----------------------------------------------------
CREATE TABLE users (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  full_name     VARCHAR(100) NOT NULL,
  username      VARCHAR(50)  NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role          ENUM('admin', 'instructor', 'student') NOT NULL,
  is_active     BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- COURSES  (FR-02)
-- -----------------------------------------------------
CREATE TABLE courses (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100) NOT NULL,
  instructor_id INT NOT NULL,
  is_active     BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT fk_courses_instructor
    FOREIGN KEY (instructor_id) REFERENCES users(id)
    ON DELETE RESTRICT
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- QUESTIONS  (FR-03)  - question bank, 4-option MCQ
-- -----------------------------------------------------
CREATE TABLE questions (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  course_id      INT NOT NULL,
  text           TEXT NOT NULL,
  option_a       VARCHAR(500) NOT NULL,
  option_b       VARCHAR(500) NOT NULL,
  option_c       VARCHAR(500) NOT NULL,
  option_d       VARCHAR(500) NOT NULL,
  correct_option CHAR(1) NOT NULL,
  CONSTRAINT chk_questions_correct CHECK (correct_option IN ('A','B','C','D')),
  CONSTRAINT fk_questions_course
    FOREIGN KEY (course_id) REFERENCES courses(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- EXAMS  (FR-04)
-- -----------------------------------------------------
CREATE TABLE exams (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  course_id    INT NOT NULL,
  title        VARCHAR(150) NOT NULL,
  start_time   DATETIME NOT NULL,
  end_time     DATETIME NOT NULL,
  duration_min INT NOT NULL,
  CONSTRAINT chk_exams_time     CHECK (end_time > start_time),
  CONSTRAINT chk_exams_duration CHECK (duration_min > 0),
  CONSTRAINT fk_exams_course
    FOREIGN KEY (course_id) REFERENCES courses(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- EXAM_QUESTIONS  (FR-04, FR-05) - score per question
-- -----------------------------------------------------
CREATE TABLE exam_questions (
  exam_id     INT NOT NULL,
  question_id INT NOT NULL,
  score       DECIMAL(5,2) NOT NULL,
  PRIMARY KEY (exam_id, question_id),
  CONSTRAINT chk_eq_score CHECK (score > 0),
  CONSTRAINT fk_eq_exam
    FOREIGN KEY (exam_id) REFERENCES exams(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_eq_question
    FOREIGN KEY (question_id) REFERENCES questions(id)
    ON DELETE RESTRICT
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- ATTEMPTS  (FR-06, FR-07, FR-09, FR-11)
-- One attempt per student per exam -> prevents duplicate submit
-- -----------------------------------------------------
CREATE TABLE attempts (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  exam_id      INT NOT NULL,
  student_id   INT NOT NULL,
  started_at   DATETIME NOT NULL,
  submitted_at DATETIME NULL,
  total_score  DECIMAL(6,2) NULL,
  status       ENUM('in_progress', 'submitted', 'expired')
               NOT NULL DEFAULT 'in_progress',
  CONSTRAINT uq_attempt_exam_student UNIQUE (exam_id, student_id),
  CONSTRAINT fk_attempts_exam
    FOREIGN KEY (exam_id) REFERENCES exams(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_attempts_student
    FOREIGN KEY (student_id) REFERENCES users(id)
    ON DELETE RESTRICT
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- ANSWERS  (FR-08, FR-10)
-- -----------------------------------------------------
CREATE TABLE answers (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  attempt_id      INT NOT NULL,
  question_id     INT NOT NULL,
  selected_option CHAR(1) NULL,
  is_correct      BOOLEAN NULL,
  CONSTRAINT uq_answer_attempt_question UNIQUE (attempt_id, question_id),
  CONSTRAINT chk_answers_option
    CHECK (selected_option IS NULL OR selected_option IN ('A','B','C','D')),
  CONSTRAINT fk_answers_attempt
    FOREIGN KEY (attempt_id) REFERENCES attempts(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_answers_question
    FOREIGN KEY (question_id) REFERENCES questions(id)
    ON DELETE RESTRICT
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Helpful indexes
-- -----------------------------------------------------
CREATE INDEX idx_questions_course ON questions(course_id);
CREATE INDEX idx_exams_course     ON exams(course_id);
CREATE INDEX idx_exams_time       ON exams(start_time, end_time);
CREATE INDEX idx_attempts_student ON attempts(student_id);
