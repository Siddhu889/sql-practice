-- MySQL 8.0.16+ | 05 library queries
USE siddhesh_sql_practice;

-- Run after 02. Questions 3, 8 and 52 change sample rows.
-- Roll back at the end so the exercise can be repeated.
START TRANSACTION;

-- 01  Books by Loni under 600
SELECT
  *
FROM books
WHERE
  author_name = 'Loni' AND cost < 600;

-- 02  Open loans
SELECT
  *
FROM issue
WHERE
  return_date IS NULL;

-- 03  Close eligible loans on 31 December 2006
UPDATE issue SET return_date = '2006-12-31'
WHERE
  lib_issue_id BETWEEN 7001 AND 7006
  AND lib_issue_id NOT IN (7005, 7006)
  AND return_date IS NULL;

-- 04  Loans lasting more than 30 days, including open loans
SELECT
  *
FROM issue
WHERE
  DATEDIFF(COALESCE(return_date, CURRENT_DATE), issue_date) > 30;

-- 05  Database books in the specified price range
SELECT
  *
FROM books
WHERE
  (
    cost BETWEEN 500 AND 750
  ) AND (
    category = 'database'
  );

-- 06  Filter by a list of categories
SELECT
  *
FROM books
WHERE
  category IN ('Science', 'Database', 'Fiction', 'Management');

-- 07  Largest penalties first
SELECT
  *
FROM members
ORDER BY
  penalty_amount DESC;

-- 08  Reprice and reclassify book 103
UPDATE books SET cost = 300, category = 'RDBMS'
WHERE
  book_no = 103;

-- 09  Sort categories alphabetically, then by descending cost
SELECT
  *
FROM books
ORDER BY
  CAST(category AS CHAR),
  cost DESC;

-- 10  Titles containing SQL
SELECT
  *
FROM books
WHERE
  book_name LIKE '%SQL%';

-- 11  Days on loan, using today for open loans
SELECT
  lib_issue_id,
  issue_date,
  return_date,
  DATEDIFF(COALESCE(return_date, CURRENT_DATE), issue_date) AS days_issued
FROM issue;

-- 12  Membership sign-up order
SELECT
  *
FROM members
ORDER BY
  acc_open_date;

-- 13  Loan count for member 101, absent from the sample
SELECT
  COUNT(*) AS total_books_issued
FROM issue
WHERE
  member_id = 101;

-- 14  Sum of penalties
SELECT
  SUM(penalty_amount) AS total_penalty_amount
FROM members;

-- 15  Number of members
SELECT
  COUNT(*) AS total_members
FROM members;

-- 16  Number of loans
SELECT
  COUNT(*) AS total_books_issued
FROM issue;

-- 17  Average membership fee
SELECT
  AVG(fees_paid) AS avg_membership_fee
FROM members;

-- 18  Books per category
SELECT
  category,
  COUNT(*) AS total_books
FROM books
GROUP BY
  category;

-- 19  Loan count for each borrowed book
SELECT
  book_no,
  COUNT(*) AS times_issued
FROM issue
GROUP BY
  book_no
ORDER BY
  times_issued DESC;

-- 20  Penalty statistics
SELECT
  MAX(penalty_amount) AS highest,
  MIN(penalty_amount) AS lowest,
  SUM(penalty_amount) AS total,
  AVG(penalty_amount) AS average_penalty
FROM members;

-- 21  Members with more than two loans
SELECT
  member_id,
  COUNT(lib_issue_id)
FROM issue
GROUP BY
  member_id
HAVING
  COUNT(lib_issue_id) > 2;

-- 22  Frequency of each member and book combination
SELECT
  member_id,
  book_no,
  COUNT(*) AS times_issued
FROM issue
GROUP BY
  member_id,
  book_no
ORDER BY
  times_issued DESC;

-- 23  Busiest months across all years
SELECT
  MONTH(issue_date) AS month,
  COUNT(*)
FROM issue
GROUP BY
  MONTH(issue_date)
ORDER BY
  COUNT(*) DESC;

-- 24  Books never borrowed
SELECT
  book_no
FROM books AS b
WHERE
  NOT EXISTS(
    SELECT
      1
    FROM issue AS i
    WHERE
      i.book_no = b.book_no
  );

-- 25  Members with at least one loan
SELECT DISTINCT
  member_id
FROM members
WHERE
  member_id IN (
    SELECT DISTINCT
      member_id
    FROM issue
  );

-- 26  Highest and lowest loan counts among borrowers, including ties
WITH counts AS (
  SELECT
    member_id,
    COUNT(*) AS loan_count
  FROM issue
  GROUP BY
    member_id
)
SELECT
  c.member_id,
  c.loan_count
FROM counts AS c
WHERE
  c.loan_count = (
    SELECT
      MAX(loan_count)
    FROM counts
  )
  OR c.loan_count = (
    SELECT
      MIN(loan_count)
    FROM counts
  )
ORDER BY
  c.member_id;

-- 27  Loans started in July or December
SELECT
  *
FROM issue
WHERE
  MONTH(issue_date) IN (12, 7);

-- 28  Database books issued in December
SELECT
  b.book_no,
  b.book_name,
  i.issue_date
FROM books AS b
JOIN issue AS i
  ON b.book_no = i.book_no
WHERE
  b.category = 'Database' AND MONTH(i.issue_date) = 12;

-- 29  Member borrowing limits
SELECT
  member_id,
  member_name,
  max_books_allowed
FROM members
ORDER BY
  max_books_allowed DESC;

-- 30  Books borrowed by Richa
SELECT
  b.book_no,
  b.book_name,
  i.issue_date,
  i.return_date
FROM books AS b
JOIN issue AS i
  ON i.book_no = b.book_no
JOIN members AS m
  ON m.member_id = i.member_id
WHERE
  m.member_id = 1;

-- 31  Members who borrowed database books
SELECT DISTINCT
  m.*
FROM members AS m
INNER JOIN issue AS i
  ON m.member_id = i.member_id
INNER JOIN books AS b
  ON i.book_no = b.book_no
WHERE
  category = 'Database';

-- 32  Most expensive books within each category
SELECT
  b.book_no,
  b.book_name,
  b.category,
  b.cost
FROM books AS b
WHERE
  b.cost = (
    SELECT
      MAX(b2.cost)
    FROM books AS b2
    WHERE
      b2.category = b.category
  );

-- 33  Loans with inconsistent dates
SELECT
  i.*
FROM issue AS i
INNER JOIN members AS m
  ON i.member_id = m.member_id
WHERE
  issue_date < acc_open_date
  OR (
    return_date IS NOT NULL AND return_date < issue_date
  );

-- 34  Members without loans
SELECT
  member_id,
  member_name
FROM members AS m
WHERE
  NOT EXISTS(
    SELECT
      1
    FROM issue AS i
    WHERE
      i.member_id = m.member_id
  );

-- 35  Other members who borrowed the same titles as Garima
SELECT DISTINCT
  m.member_id,
  m.member_name
FROM members AS m
JOIN issue AS i
  ON m.member_id = i.member_id
WHERE
  m.member_id <> 2
  AND i.book_no IN (
    SELECT
      book_no
    FROM issue
    WHERE
      member_id = 2
  );

-- 36  Open loans older than 30 days
SELECT
  book_name,
  cost
FROM books AS b
INNER JOIN issue AS i
  ON b.book_no = i.book_no
WHERE
  return_date IS NULL AND DATEDIFF(CURRENT_DATE, issue_date) > 30;

-- 37  Authors with several titles
SELECT
  author_name,
  GROUP_CONCAT(book_name SEPARATOR ',') AS books
FROM books
GROUP BY
  author_name
HAVING
  COUNT(author_name) > 1;

-- 38  Names of the most and least frequent borrowers, including ties
WITH counts AS (
  SELECT
    member_id,
    COUNT(*) AS loan_count
  FROM issue
  GROUP BY
    member_id
)
SELECT
  c.member_id,
  m.member_name,
  c.loan_count
FROM counts AS c
JOIN members AS m
  ON m.member_id = c.member_id
WHERE
  c.loan_count = (
    SELECT
      MAX(loan_count)
    FROM counts
  )
  OR c.loan_count = (
    SELECT
      MIN(loan_count)
    FROM counts
  )
ORDER BY
  c.member_id;

-- 39  Three most expensive books
SELECT
  *
FROM books
ORDER BY
  cost DESC
LIMIT 3;

-- 40  Cost of books still on loan
SELECT
  SUM(cost) AS `Total Cost`
FROM books AS b
INNER JOIN issue AS i
  ON b.book_no = i.book_no
WHERE
  return_date IS NULL;

-- 41  Most frequently borrowed books, including ties
WITH counts AS (
  SELECT
    book_no,
    COUNT(*) AS times_issued
  FROM issue
  GROUP BY
    book_no
)
SELECT
  b.*,
  c.times_issued
FROM books AS b
JOIN counts AS c
  ON b.book_no = c.book_no
WHERE
  c.times_issued = (
    SELECT
      MAX(times_issued)
    FROM counts
  );

-- 42  Loans to lifetime members
SELECT
  COUNT(*) AS `total books issued`
FROM issue AS i
INNER JOIN members AS m
  ON i.member_id = m.member_id
WHERE
  membership_type = 'Lifetime';

-- 43  Membership counts by plan
SELECT
  membership_type,
  COUNT(*)
FROM members
GROUP BY
  membership_type
ORDER BY
  COUNT(*) DESC;

-- 44  First five members by opening date
SELECT
  *
FROM members
ORDER BY
  acc_open_date
LIMIT 5;

-- 45  Borrowers in December 2006
SELECT DISTINCT
  m.member_id,
  m.membership_type
FROM members AS m
JOIN issue AS i
  ON m.member_id = i.member_id
WHERE
  issue_date BETWEEN '2006-12-01' AND '2006-12-31';

-- 46  Members with open loans
SELECT DISTINCT
  m.member_id,
  m.member_name
FROM members AS m
JOIN issue AS i
  ON m.member_id = i.member_id
WHERE
  i.return_date IS NULL;

-- 47  Other members who joined on the same day as Garima
SELECT
  *
FROM members
WHERE
  member_id <> 2
  AND acc_open_date = (
    SELECT
      acc_open_date
    FROM members
    WHERE
      member_id = 2
  );

-- 48  December borrowers of books by Loni
SELECT DISTINCT
  i.member_id
FROM issue AS i
JOIN books AS b
  ON i.book_no = b.book_no
WHERE
  b.author_name = 'Loni' AND MONTH(i.issue_date) = 12;

-- 49  Least borrowed authors among authors borrowed by lifetime members
WITH author_loans AS (
  SELECT
    b.author_name,
    COUNT(*) AS loan_count
  FROM books AS b
  JOIN issue AS i
    ON b.book_no = i.book_no
  JOIN members AS m
    ON i.member_id = m.member_id
  WHERE
    m.membership_type = 'Lifetime'
  GROUP BY
    b.author_name
)
SELECT
  author_name,
  loan_count
FROM author_loans
WHERE
  loan_count = (
    SELECT
      MIN(loan_count)
    FROM author_loans
  );

-- 50  Borrowers of Scott Urman books costing more than 300
SELECT DISTINCT
  m.member_name
FROM books AS b
JOIN issue AS i
  ON b.book_no = i.book_no
JOIN members AS m
  ON m.member_id = i.member_id
WHERE
  b.cost > 300 AND b.author_name = 'Scott Urman';

-- 51  Lifetime members who joined in 2006 and borrowed exactly once
SELECT
  m.member_id,
  m.member_name,
  COUNT(*) AS loan_count
FROM members AS m
JOIN issue AS i
  ON m.member_id = i.member_id
WHERE
  membership_type = 'Lifetime' AND acc_open_date BETWEEN '2006-01-01' AND '2006-12-31'
GROUP BY
  m.member_id,
  m.member_name
HAVING
  COUNT(*) = 1;

-- 52  Set Garima's penalty and check the change
UPDATE members SET penalty_amount = 100
WHERE
  member_id = 2;
SELECT member_id, penalty_amount FROM members WHERE member_id = 2;
ROLLBACK;
