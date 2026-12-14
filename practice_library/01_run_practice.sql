-- LEARNING ONLY: library lending example, not the B103 e-commerce submission.
-- Run once against a new practice schema. Does not modify ecommerce_db.
CREATE DATABASE IF NOT EXISTS b103_learning_library CHARACTER SET utf8mb4;
USE b103_learning_library;

CREATE TABLE members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    member_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,
    CONSTRAINT uq_members_email UNIQUE (email)
) ENGINE=InnoDB;

CREATE TABLE authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    author_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    author_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    copies_available INT NOT NULL DEFAULT 0,
    CONSTRAINT fk_books_author FOREIGN KEY (author_id)
        REFERENCES authors(author_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_books_copies CHECK (copies_available >= 0)
) ENGINE=InnoDB;

CREATE TABLE loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    borrowed_on DATE NOT NULL,
    returned_on DATE NULL,
    CONSTRAINT fk_loans_member FOREIGN KEY (member_id) REFERENCES members(member_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_loans_book FOREIGN KEY (book_id) REFERENCES books(book_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_loans_dates CHECK (returned_on IS NULL OR returned_on >= borrowed_on),
    INDEX idx_loans_borrowed_on (borrowed_on)
) ENGINE=InnoDB;

-- Synthetic sample rows, not real personal data.
INSERT INTO members (member_id,member_name,email) VALUES
(1,'Sample Member A','a@example.invalid'),(2,'Sample Member B','b@example.invalid'),
(3,'Sample Member C','c@example.invalid');
INSERT INTO authors (author_id,author_name) VALUES (1,'Sample Author A'),(2,'Sample Author B');
INSERT INTO books (book_id,author_id,title,copies_available) VALUES
(1,1,'Practice SQL Basics',3),(2,1,'Practice Data Models',2),(3,2,'Practice Reporting',1);
INSERT INTO loans (loan_id,member_id,book_id,borrowed_on,returned_on) VALUES
(1,1,1,'2026-01-10','2026-01-17'),(2,2,2,'2026-01-12',NULL),(3,1,3,'2026-01-15',NULL);

CREATE VIEW v_library_loan_details AS
SELECT l.loan_id,m.member_name,b.title,l.borrowed_on,l.returned_on
FROM loans l JOIN members m ON l.member_id=m.member_id
JOIN books b ON l.book_id=b.book_id;

-- CRUD practice on a disposable row; rollback leaves baseline data intact.
START TRANSACTION;
INSERT INTO members (member_name,email) VALUES ('Temporary Member','temporary@example.invalid');
SET @practice_id = LAST_INSERT_ID();
SELECT * FROM members WHERE member_id=@practice_id;
UPDATE members SET member_name='Updated Temporary Member' WHERE member_id=@practice_id;
SELECT * FROM members WHERE member_id=@practice_id;
DELETE FROM members WHERE member_id=@practice_id;
ROLLBACK;

-- Verification; inspect each result tab.
SHOW TABLES;
SELECT 'members' AS entity, COUNT(*) AS row_count FROM members
UNION ALL SELECT 'authors',COUNT(*) FROM authors
UNION ALL SELECT 'books',COUNT(*) FROM books
UNION ALL SELECT 'loans',COUNT(*) FROM loans;
SELECT * FROM v_library_loan_details ORDER BY loan_id;
SELECT COUNT(*) AS open_loans FROM loans WHERE returned_on IS NULL;
