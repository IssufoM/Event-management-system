/* ---------------------------------------------------------------
   EVENT MANAGEMENT SYSTEM - Step 5: live demonstration
   Section 3 contains statements that are rejected on purpose.
   Steps 1 to 3 reset the database to its original state.
   --------------------------------------------------------------- */
USE event_management_db;

/* ===== 1. SELLING A TICKET ===== */

-- 1a: A new participant (INSERT)
INSERT INTO Participants (first_name, last_name, email, city)
VALUES ('Emma', 'Lorenz', 'emma.lorenz@example.com', 'Berlin');
SET @emma = LAST_INSERT_ID();

-- 1b: Tickets left before the sale (ticket type 11: AI conference, Standard)
SELECT type_name, price, tickets_left FROM Ticket_Types WHERE ticket_type_id = 11;

-- 1c: One call creates the registration AND the payment
CALL RegisterParticipant(@emma, 11, 'PayPal', @reg);
SELECT r.registration_id, r.registration_status, p.payment_type, p.amount
FROM Registrations r
INNER JOIN Payments p ON r.registration_id = p.registration_id
WHERE r.registration_id = @reg;

-- 1d: The trigger took one ticket out of the stock
SELECT type_name, price, tickets_left FROM Ticket_Types WHERE ticket_type_id = 11;

/* ===== 2. CANCELLING A TICKET ===== */

CALL CancelRegistration(@reg);

-- 2a: The payment stays and a refund row was added
SELECT payment_type, amount FROM Payments
WHERE registration_id = @reg ORDER BY payment_id;

-- 2b: The ticket is back on sale
SELECT type_name, tickets_left FROM Ticket_Types WHERE ticket_type_id = 11;

/* ===== 3. TESTS WITH WRONG DATA ===== */

-- 3a: Error "This ticket type is sold out"
CALL RegisterParticipant(@emma, 13, 'PayPal', @x);

-- 3b: Error "Registration is closed for this event"
CALL RegisterParticipant(@emma, 1, 'PayPal', @x);

-- 3c: Error "Participant already has a ticket for this event"
--     (the first call works, the second one fails)
CALL RegisterParticipant(@emma, 12, 'PayPal', @reg2);
CALL RegisterParticipant(@emma, 11, 'PayPal', @x);

-- 3d: Error "Venue is already booked on these dates"
INSERT INTO Events (title, start_date, end_date, category_id, venue_id, organizer_id)
VALUES ('Second Conference', '2027-01-22', '2027-01-23', 1, 1, 3);

-- 3e: Error "Speaker already has a session at this time"
INSERT INTO Sessions (event_id, session_title, start_time, end_time)
VALUES (6, 'Parallel Talk', '2027-01-21 10:00:00', '2027-01-21 11:00:00');
INSERT INTO Session_Speakers (session_id, speaker_id) VALUES (LAST_INSERT_ID(), 3);

-- 3f: Error "More tickets than seats in the venue"
INSERT INTO Ticket_Types (event_id, type_name, price, tickets_total)
VALUES (7, 'Extra', 80.00, 50);

-- 3g: Error from a CHECK constraint: the end is before the start
INSERT INTO Events (title, start_date, end_date, category_id, venue_id, organizer_id)
VALUES ('Wrong Dates', '2027-05-10', '2027-05-09', 1, 1, 1);

-- 3h: Error from a foreign key: this venue has events
DELETE FROM Venues WHERE venue_id = 1;

/* ===== 4. UPDATE AND DELETE ===== */

-- 4a: A price change is logged, and old registrations keep their price
UPDATE Ticket_Types SET price = 179.00 WHERE ticket_type_id = 11;
SELECT ticket_type_id, old_price, new_price FROM Ticket_Price_Log;

-- 4b: The workshop gets 3 more places, tickets_left follows automatically
UPDATE Ticket_Types SET tickets_total = 8 WHERE ticket_type_id = 13;
SELECT type_name, tickets_total, tickets_left FROM Ticket_Types WHERE ticket_type_id = 13;

-- 4c: Deleting the parallel session
DELETE FROM Sessions WHERE session_title = 'Parallel Talk' AND event_id = 6;
CALL GetEventProgramme(6);
