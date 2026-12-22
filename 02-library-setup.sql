-- MySQL 8.0.16+ | 02 library setup
USE siddhesh_sql_practice;

-- Start with unkeyed tables, then add constraints to the practice data.
CREATE TABLE members (
    member_id INT, member_name VARCHAR(20), member_address VARCHAR(50),
    acc_open_date DATE, membership_type VARCHAR(20), fees_paid INT,
    max_books_allowed INT, penalty_amount DECIMAL(7,2)
);
CREATE TABLE books (
    book_no INT, book_name VARCHAR(30), author_name VARCHAR(30),
    cost DECIMAL(7,2), category CHAR(10)
);
CREATE TABLE issue (
    lib_issue_id INT, book_no INT, member_id INT, issue_date DATE, return_date DATE
);
DESCRIBE members;
DESCRIBE books;
DESCRIBE issue;

ALTER TABLE members
    ADD PRIMARY KEY (member_id),
    MODIFY member_name VARCHAR(30),
    ADD CONSTRAINT chk_type CHECK (membership_type IN
        ('Lifetime','Annual','Half Yearly','Quarterly'));
ALTER TABLE issue ADD COLUMN reference_code CHAR(30);
ALTER TABLE issue DROP COLUMN reference_code;
RENAME TABLE issue TO lib_issue;

-- Fictional names and fixed dates keep the practice results reproducible.
INSERT INTO members VALUES
    (1,'Richa Demo','Pune','2005-12-10','Lifetime',25000,5,50),
    (2,'Garima Demo','Pune','2006-01-10','Annual',1000,3,NULL),
    (3,'Amit Demo','Mumbai','2007-01-10','Half Yearly',2000,4,0),
    (4,'Suresh Demo','Delhi','2008-05-12','Annual',1500,3,100),
    (5,'Priya Demo','Pune','2006-02-14','Quarterly',500,2,0),
    (6,'Neha Demo','Chennai','2006-01-10','Lifetime',30000,6,200),
    (7,'Karan Demo','Bangalore','2008-07-09','Annual',1200,3,50);
ALTER TABLE members MODIFY member_name VARCHAR(20);

-- A limit of 110 is possible before adding the check. Save a snapshot.
INSERT INTO members VALUES (8,'Test','Pune','2020-01-01','Annual',2000,110,0);
CREATE TABLE member_snapshot AS SELECT * FROM members;
SELECT * FROM member_snapshot WHERE max_books_allowed >= 100;
-- Fix the existing violation before enforcing the rule.
UPDATE members SET max_books_allowed = 10 WHERE member_id = 8;
ALTER TABLE members
    ADD CONSTRAINT chk_max_books CHECK (max_books_allowed < 100),
    ADD CONSTRAINT chk_penalty CHECK (penalty_amount <= 1000);

ALTER TABLE books
    ADD PRIMARY KEY (book_no),
    MODIFY book_name VARCHAR(30) NOT NULL,
    MODIFY category ENUM('System','Fiction','Database','RDBMS','Others');
INSERT INTO books VALUES
    (101,'Let us C','Denis Ritchie',450,'System'),
    (102,'Oracle - Complete Ref','Loni',550,'Database'),
    (103,'Mastering SQL','Loni',250,'Database'),
    (104,'PL SQL-Ref','Scott Urman',750,'Database'),
    (105,'Java Complete Ref','Herbert',600,'System'),
    (106,'Python Basics','David',400,'Others');
-- Expected error in strict mode. Science is outside the allowed categories.
-- INSERT INTO books VALUES (107,'National Geographic','Adis Scott',1000,'Science');

RENAME TABLE lib_issue TO issue;
ALTER TABLE issue
    ADD PRIMARY KEY (lib_issue_id),
    ADD CONSTRAINT fk_book FOREIGN KEY (book_no) REFERENCES books (book_no),
    ADD CONSTRAINT fk_member FOREIGN KEY (member_id) REFERENCES members (member_id);
INSERT INTO issue VALUES
    (7001,101,1,'2006-12-10',NULL),
    (7002,102,2,'2006-12-25',NULL),
    (7003,104,1,'2006-01-15',NULL),
    (7004,101,1,'2006-07-04',NULL),
    (7005,104,2,'2006-11-06',NULL),
    (7006,101,3,'2006-02-18',NULL);

-- An orphan row prevents the foreign key from being restored.
ALTER TABLE issue DROP FOREIGN KEY fk_book, DROP FOREIGN KEY fk_member;
INSERT INTO issue VALUES (8001,101,999,'2007-01-01',NULL);
SELECT * FROM issue WHERE member_id NOT IN (SELECT member_id FROM members);
DELETE FROM issue WHERE lib_issue_id = 8001;
ALTER TABLE issue
    ADD CONSTRAINT fk_book FOREIGN KEY (book_no) REFERENCES books (book_no),
    ADD CONSTRAINT fk_member FOREIGN KEY (member_id) REFERENCES members (member_id);

-- Expected failures while related loans exist. Keep these commented.
-- DELETE FROM members WHERE member_id = 1;
-- DELETE FROM books WHERE category NOT IN ('RDBMS','Database');
-- DROP TABLE members;
-- DROP TABLE books;

UPDATE issue SET return_date = DATE_ADD(issue_date, INTERVAL 15 DAY)
WHERE lib_issue_id IN (7004,7005);
DELETE FROM issue WHERE member_id = 1 AND issue_date < '2006-12-10';
SELECT * FROM members;
SELECT * FROM books;
SELECT * FROM issue;
