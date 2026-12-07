# DERMS PostgreSQL Database Backend

This repository contains the PostgreSQL relational database backend for the **Digital Examination and Results Management System (DERMS)**, developed for **DCOMP 114 (Database Systems)** at Limkokwing University of Creative Technology (Sierra Leone) as part of the joint project with **PROG211 (Object-Oriented Programming 1)**.

## How This Supports the OOP 1 Application

The DERMS desktop application (built with Python 3.13 and PyQt6) connects to PostgreSQL (`derms_database`) through `psycopg2` and the `DatabaseConnection` data-access layer. PostgreSQL provides persistent storage, primary/foreign key relationships, `UNIQUE` and `CHECK` constraints, automated grading via triggers, reporting views, and transactional safety for student, lecturer, course, enrollment, result, and system user records.

## Repository Structure

- `diagrams/` — Physical model / ERD (`DERMS_Physical_Model.drawio` and exported image)
- `sql/01_create_schema.sql` — Tables, keys, constraints, indexes, functions, triggers, and views
- `sql/02_sample_data.sql` — Sample records for testing and demonstration
- `sql/03_project_queries.sql` — CRUD, JOIN, view, and summary queries
- `sql/04_transactions_and_tests.sql` — Transaction examples (`BEGIN`, `COMMIT`, `ROLLBACK`) and constraint/trigger verification
- `testing/database_test_results.md` — Recorded database test cases and outcomes

## Setup Instructions

1. Install **PostgreSQL** and open **pgAdmin 4** (or `psql`).
2. Create a database named `derms_database`.
3. Run `sql/01_create_schema.sql` to create the tables, constraints, indexes, function, trigger, and view.
4. Run `sql/02_sample_data.sql` to load demonstration records.
5. Run queries from `sql/03_project_queries.sql` and `sql/04_transactions_and_tests.sql` to verify functionality.
6. Configure local database connection parameters in your Python/PyQt6 project without committing secrets or credentials.

## Main Database Features

- **3NF Relational Schema:** `students`, `lecturers`, `courses`, `enrollments`, `results`, and `system_users`
- **Integrity Rules:** Primary keys, foreign keys (`ON DELETE CASCADE` / `ON DELETE SET NULL`), `UNIQUE` constraints, and `CHECK` constraints (such as scores between `0` and `100` and positive credit hours)
- **Database Objects:** `student_results_view`, performance indexes, `calculate_grade()`, and `trg_set_result_grade`
- **Transactions:** Explicit `BEGIN`, `COMMIT`, and `ROLLBACK` handling for multi-step or invalid operations