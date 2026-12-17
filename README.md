# Event Management System (MySQL)

Module B103 · Gisma University of Applied Sciences

Project report: [docs/Project_Report.pdf](docs/Project_Report.pdf)

This database helps to plan events and sell tickets. It stores venues, organizers, sessions, speakers, participants, registrations, payments and feedback, and it protects the rules that matter: no double-booked venue, no double-booked speaker, and never more tickets than seats.

## Design

![ER diagram](docs/er_diagram.png)

There are 13 tables. `Session_Speakers` connects sessions and speakers (M:M), and `Registrations` connects participants and ticket types (M:M).

The diagram code is in `docs/db_diagram.dbml`.

## Installation

The project runs on MySQL 8.0.16 or newer. The scripts in the `sql` folder are executed in this order:

1. `01_create_tables.sql` (drops an existing `event_management_db` first)
2. `02_triggers_procedures.sql`
3. `03_insert_data.sql`

Further scripts:

- `04_queries.sql`: queries for participants, organizers and management
- `05_demo.sql`: buying and cancelling a ticket, tests with wrong data, updates and deletes
- `06_csv_and_access.sql`: CSV import, ALTER TABLE, user rights

## Most useful commands

```sql
CALL GetEventProgramme(6);                        -- programme with speakers
CALL RegisterParticipant(18, 11, 'PayPal', @id);  -- buy a ticket
CALL CancelRegistration(@id);                     -- cancel and refund
SELECT * FROM vw_event_sales;                     -- tickets and income
```

The results are in `docs/query_outputs.txt` and as screenshots in the report. All data is fictional.
