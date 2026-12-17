/* ---------------------------------------------------------------
   EVENT MANAGEMENT SYSTEM - Step 6: CSV import,
   ALTER TABLE, and a user for the entrance desk.
   The CSV path is relative to the project folder. The client
   must allow local files (OPT_LOCAL_INFILE=1).
   --------------------------------------------------------------- */
USE event_management_db;
SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'data/new_participants.csv'
INTO TABLE Participants
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(first_name, last_name, email, phone, city);

SELECT participant_id, first_name, last_name, city
FROM Participants ORDER BY participant_id DESC LIMIT 3;

-- Adding and removing a column later
ALTER TABLE Venues ADD COLUMN is_accessible BOOLEAN NOT NULL DEFAULT TRUE;
SELECT venue_name, is_accessible FROM Venues;
ALTER TABLE Venues DROP COLUMN is_accessible;

-- The entrance desk may read registrations and participants, not payments
CREATE USER IF NOT EXISTS 'entrance_desk'@'localhost' IDENTIFIED BY 'Desk_Entry_2026';
GRANT SELECT ON event_management_db.Registrations TO 'entrance_desk'@'localhost';
GRANT SELECT ON event_management_db.Participants  TO 'entrance_desk'@'localhost';
SHOW GRANTS FOR 'entrance_desk'@'localhost';
