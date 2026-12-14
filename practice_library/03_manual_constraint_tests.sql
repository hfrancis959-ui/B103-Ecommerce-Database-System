-- Run the USE statement first. Each test below is intentionally invalid.
-- Uncomment and execute ONE test at a time; record actual error text.
-- Do not interpret expected failures as installation errors.
USE b103_learning_library;
-- Duplicate email: expected UNIQUE violation.
-- INSERT INTO members(member_name,email) VALUES ('Duplicate','a@example.invalid');
-- Missing foreign key: expected referential integrity violation.
-- INSERT INTO books(author_id,title,copies_available) VALUES (99999,'Invalid',1);
-- Negative quantity: expected CHECK violation.
-- UPDATE books SET copies_available=-1 WHERE book_id=1;
-- Invalid dates: expected CHECK violation.
-- INSERT INTO loans(member_id,book_id,borrowed_on,returned_on) VALUES (1,1,'2026-01-20','2026-01-19');
-- Verify no invalid test modified the baseline:
SELECT COUNT(*) AS members_count FROM members;
SELECT COUNT(*) AS books_count FROM books;
SELECT COUNT(*) AS loans_count FROM loans;
