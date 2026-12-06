# DATABASE-G6
MySQL database activity for the **PULSE** student concern tracking system (IT2R3, Group 6).

## About
PULSE records concerns that students submit about school facilities, assigns each concern to an official, and keeps the officials' responses. The database is `pulse_it2r3` and has six tables:
`student`, `category`, `official`, `concern`, `assignment`, `response`

## Files
| File | Description |
|---|---|
| `g6_pulse_db_ddl_qry.sql` | Full script: database and table creation, sample data, constraints, DDL operations, constraint tests, PULSE reporting queries, and the DML scenarios |

## DML scenarios covered
- INSERT (single, multiple, default values, copy records, upsert)
- SELECT with operators (comparison, BETWEEN, IN, LIKE, IS NULL)
- Aggregates and GROUP BY / HAVING
- Joins (INNER, LEFT, three-table)
- Subqueries and functions
- UPDATE and DELETE (including foreign key errors)
- Transactions (COMMIT, ROLLBACK, SAVEPOINT)
- Business reports (status counts, official workload, response time)

Every data change is run inside `START TRANSACTION` and ended with `ROLLBACK`, unless the scenario practices `COMMIT`.

## How to run
1. Use MySQL 8.0.16 or later (needed for CHECK constraints).
2. Open the SQL file in VS Code (or any MySQL client) connected to your server.
3. Run the statements from top to bottom, one block at a time.
4. The statements marked "expected error" are meant to fail.

## Contributions
| Member | Part |
|---|---|
| Ckalil Camama | Setup and INSERT scenarios |
| Andre Seville | SELECT, operators, aggregates |
| Michael Arda | Joins, subqueries and functions |
| Theo Buenafe | UPDATE and DELETE scenarios |
| Prince Calio | Transactions and business reports |

