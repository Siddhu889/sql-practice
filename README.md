# MySQL practice

Six scripts from my SQL coursework cover table design, data changes, employee reports, library loans and stored routines. The examples use a dedicated practice database and sample records.

## Run in MySQL Workbench

Use a local MySQL 8.0.16 or newer practice server with InnoDB. Open each file and run the full script in the order below. Stop on the first error. If the database `siddhesh_sql_practice` already exists, use a fresh practice instance. The setup scripts create tables and change data.

| Order | Script | What to look for |
|---|---|---|
| 01 | [Schema basics](01-schema-basics.sql) | Compare salary checks and defaults. Inspect a composite foreign key. |
| 02 | [Library setup](02-library-setup.sql) | Add constraints, repair an invalid borrowing limit and remove an orphan loan. |
| 03 | [Employee setup](03-employee-setup.sql) | Insert sample rows, update salaries and handle missing email values. |
| 04 | [Employee queries](04-employee-queries.sql) | Use aliases, filters, sorting and aggregates in 21 exercises. |
| 05 | [Library queries](05-library-queries.sql) | Explore loans with dates, joins, grouping, subqueries and common table expressions in 52 exercises. |
| 06 | [Cursor and function](06-cursor-and-function.sql) | Apply two salary rules with a cursor and change an address with a stored function. |

Run 01, 02, 03 and 06 once. Script 04 reads the tables from 03. Script 05 uses the tables from 02 and rolls back its updates at the end. In 06, rerun only the example starting at `START TRANSACTION` to repeat the demo. Routine creation requires suitable MySQL permissions.

## Check the results

- **Employee payroll** — Query 6 in script 04 should return 118580.00 for ten employees after a 10% raise.
- **Outstanding loans** — Query 40 in script 05 should return 450.00. The earlier update leaves only loan 7006 open until the rollback.
- **Data quality** — Query 33 in script 05 catches a loan dated before the member opened the account. Query 13 returns zero because member 101 is absent.
- **Cursor** — Script 06 should show salaries of 60500.00, 48000.00 and 60000.00 in ID order. The employee in Mumbai receives no raise. The address change for employee 2 should display Nashik before rollback.

## Notes on the exercises

The scripts adapt five assignment transcripts and one routine exercise. I kept the intentionally failing examples as comments or showed how to repair the data first. The employee table stores missing emails as NULL so the unique constraint remains valid. The query uses COALESCE to display a readable label.

[Siddhesh Bhujbal on GitHub](https://github.com/Siddhu889)
