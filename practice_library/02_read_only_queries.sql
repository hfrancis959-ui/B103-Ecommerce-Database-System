USE b103_learning_library;
SHOW TABLES;
SHOW CREATE TABLE loans;
SELECT * FROM v_library_loan_details ORDER BY loan_id;
SELECT m.member_name, COUNT(l.loan_id) AS loan_count
FROM members m LEFT JOIN loans l ON m.member_id=l.member_id
GROUP BY m.member_id,m.member_name ORDER BY loan_count DESC,m.member_id;
SELECT b.title FROM books b WHERE b.book_id IN (SELECT book_id FROM loans WHERE returned_on IS NULL);
EXPLAIN SELECT * FROM loans WHERE borrowed_on >= '2026-01-12';
SHOW INDEX FROM loans;
