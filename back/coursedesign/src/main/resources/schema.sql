-- User table
CREATE TABLE user
(
    id          INT PRIMARY KEY AUTO_INCREMENT,
    username    VARCHAR(50)  NOT NULL UNIQUE,
    password    VARCHAR(100) NOT NULL,
    email       VARCHAR(100),
    phone       VARCHAR(20),
    role        INT       DEFAULT 1 COMMENT 'User role 0-Admin 1-Regular user',
    status      INT       DEFAULT 1 COMMENT 'User status 0-Disabled 1-Enabled',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- User info table
CREATE TABLE user_info
(
    id        INT PRIMARY KEY AUTO_INCREMENT,
    user_id   INT NOT NULL,
    real_name VARCHAR(50),
    gender    INT DEFAULT 0 COMMENT 'Gender 0-Unknown 1-Male 2-Female',
    avatar    VARCHAR(200)
);
-- Question table
CREATE TABLE question
(
    id          INT PRIMARY KEY AUTO_INCREMENT,
    content     TEXT NOT NULL,
    type        INT  NOT NULL COMMENT 'Question type 1-Single choice 2-Multiple choice 3-Judgment',
    subject     VARCHAR(100) COMMENT 'Subject category',
    difficulty  INT       DEFAULT 1 COMMENT 'Difficulty level 1-5',
    description TEXT COMMENT 'Question description (source, knowledge points, etc.)',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    creator_id  INT,
    status      INT       DEFAULT 1 COMMENT 'Status 0-Disabled 1-Enabled'
);
-- Question info table
CREATE TABLE question_info
(
    id          INT PRIMARY KEY AUTO_INCREMENT,
    question_id INT          NOT NULL,
    option_a    VARCHAR(200),
    option_b    VARCHAR(200),
    option_c    VARCHAR(200),
    option_d    VARCHAR(200),
    option_e    VARCHAR(200),
    option_f    VARCHAR(200),
    answer      VARCHAR(100) NOT NULL,
    analysis    TEXT
);

-- Question category table
CREATE TABLE question_category
(
    id          INT PRIMARY KEY AUTO_INCREMENT,
    name        VARCHAR(100) NOT NULL,
    description TEXT,
    creator_id  INT,
    status      INT       DEFAULT 1 COMMENT 'Status 0-Disabled 1-Enabled',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Exam record table
CREATE TABLE exam_record
(
    id             INT PRIMARY KEY AUTO_INCREMENT,
    user_id        INT          NOT NULL,
    paper_id       INT          NOT NULL,
    paper_name     VARCHAR(100) NOT NULL,
    exam_type      INT       DEFAULT 1 COMMENT 'Exam type 1-Official exam 2-Practice exam 3-Chapter practice',
    total_score    INT       DEFAULT 100,
    user_score     INT       DEFAULT 0,
    question_count INT       DEFAULT 0,
    correct_count  INT       DEFAULT 0,
    start_time     TIMESTAMP    NULL,
    end_time       TIMESTAMP    NULL,
    time_used      INT       DEFAULT 0 COMMENT 'Time used (seconds)',
    status         INT       DEFAULT 0 COMMENT 'Status 0-Unfinished 1-Completed 2-Graded',
    create_time    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
);

-- Paper table
CREATE TABLE paper
(
    id          INT PRIMARY KEY AUTO_INCREMENT,
    name        VARCHAR(100) NOT NULL,
    description TEXT,
    type        INT          NOT NULL COMMENT 'Paper type 1-Fixed paper 2-Random paper',
    total_time  INT COMMENT 'Exam duration (minutes)',
    total_score INT       DEFAULT 100,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    creator_id  INT,
    status      INT       DEFAULT 1 COMMENT 'Status 0-Disabled 1-Enabled'
);


-- Exam arrangement table
CREATE TABLE exam_arrangement
(
    id          INT PRIMARY KEY AUTO_INCREMENT,
    name        VARCHAR(100) NOT NULL,
    paper_id    INT          NOT NULL,
    status      INT       DEFAULT 0 COMMENT 'Exam status 0-Not started 1-In progress 2-Ended',
    exam_place  VARCHAR(200),
    start_time  TIMESTAMP    NULL,
    end_time    TIMESTAMP    NULL,
    total_time  INT,
    creator_id  INT,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);



-- User answer table
CREATE TABLE user_answer
(
    id             INT PRIMARY KEY AUTO_INCREMENT,
    exam_record_id INT NOT NULL,
    question_id    INT NOT NULL,
    user_answer    TEXT,
    correct_answer TEXT,
    is_correct     INT       DEFAULT 0 COMMENT 'Whether correct 0-Wrong 1-Correct',
    score          INT       DEFAULT 0,
    question_score INT       DEFAULT 1,
    create_time    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
);



-- User question record table (wrong questions, favorites, etc.)
CREATE TABLE user_question_record
(
    id          INT PRIMARY KEY AUTO_INCREMENT,
    user_id     INT NOT NULL,
    question_id INT NOT NULL,
    record_type INT NOT NULL COMMENT 'Record type 1-Wrong question 2-Favorite',
    user_answer VARCHAR(100),
    is_correct  INT       DEFAULT 0 COMMENT 'Whether correct 0-Wrong 1-Correct',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
);

-- Paper question association table
CREATE TABLE paper_question
(
    id          INT PRIMARY KEY AUTO_INCREMENT,
    paper_id    INT NOT NULL,
    question_id INT NOT NULL,
    score       INT DEFAULT 1,
    sort        INT DEFAULT 0
);

-- Score table
CREATE TABLE score
(
    id                  INT PRIMARY KEY AUTO_INCREMENT,
    user_id             INT           NOT NULL,
    exam_arrangement_id INT           NOT NULL,
    score               DECIMAL(5, 2) NOT NULL,
    status              INT       DEFAULT 0 COMMENT 'Status 0-Unpublished 1-Published',
    create_time         TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time         TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

);