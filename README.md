# Data Transformer

Data Transformer is a MySQL project that practices joins, subqueries, date and string functions, window functions, and `CASE` expressions using a small corporate analysis dataset.

## Requirements

- MySQL 8.0 or later
- MySQL Workbench or another MySQL client

## Run the project

1. Download or clone this repository.
2. Open `data_transformer.sql` in your MySQL client.
3. Execute the script from top to bottom.
4. The script selects the `data_transformer` database and runs each example query against the sample records.

**Reset warning:** the script begins by dropping and recreating the `data_transformer` database. Running it again replaces that database with the original sample data. Back up any data you want to keep before rerunning it.

## Tables

| Table | Description |
|---|---|
| `Customers` | Customer first and last names, email, and registration date |
| `Orders` | Customer-linked orders with order date and total amount |
| `Employees` | Employee name, department, hire date, and salary |

`Orders.CustomerID` references `Customers.CustomerID`. The foreign key prevents deleting customers who have orders. The schema uses primary keys, a unique customer email, nonnegative amount and salary checks, and indexes for customer order lookups.

## Queries covered

The SQL file includes all 17 requested examples:

1. Inner join of orders and customers
2. Left join showing all customers and any orders
3. Right join showing all orders and matching customers
4. Full outer join behavior using a MySQL-compatible `LEFT JOIN` / `RIGHT JOIN` and `UNION` pattern
5. Customers with orders above the average order amount
6. Employees above average salary
7. Extracting order year and month
8. Days between an order date and today
9. Formatting order dates as `DD-MMM-YYYY`
10. Combining customer first and last names
11. Replacing `John` with `Jonathan` in query output
12. Uppercase first names and lowercase last names
13. Trimming spaces from email output
14. Running total using a window function
15. Order ranking using `RANK()`
16. Tiered discounts using `CASE`
17. Salary categories using `CASE`

## Assumptions

- The screenshots specify SQL but not a database vendor. This project targets MySQL 8.0 because it supports the required window functions and provides `DATE_FORMAT`, `DATEDIFF`, `YEAR`, and `MONTH`.
- MySQL does not support a direct `FULL OUTER JOIN`; query 4 uses the equivalent left/right join union pattern.
- Orders reference existing customers, so the sample data has no orphan orders. The join examples show matched and unmatched customers; a full join can still be expressed to include unmatched orders if such rows exist.
- The sample customer email for John intentionally contains surrounding spaces so the `TRIM()` example has a visible result. Email uniqueness applies to the stored values before trimming.
- A discount is 10% when an order is greater than 1000, 5% when greater than 500 and up to 1000, and 0% otherwise. Thresholds use strict greater-than comparisons as shown in the assignment examples.
- Salary categories are High at 70000 or more, Medium at 50000 or more but below 70000, and Low below 50000. These thresholds are assumptions because the assignment does not set them.
- Salaries and order totals use a generic currency unit because the assignment provides no currency.
- Running totals are ordered by order date and then order ID to make the sequence deterministic.

## Files

- `data_transformer.sql` — database schema, sample data, and all query examples.
- `README.md` — setup instructions, query summary, and assumptions.
