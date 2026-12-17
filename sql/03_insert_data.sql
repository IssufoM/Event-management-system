/* ---------------------------------------------------------------
   EVENT MANAGEMENT SYSTEM - Step 3: sample data
   All people, companies and venues are invented.
   The triggers from step 2 check every row while it is inserted.
   --------------------------------------------------------------- */
USE event_management_db;

INSERT INTO Venues (venue_name, street, city, capacity) VALUES
('Kongresshalle am Kanal', 'Kanalweg 12', 'Berlin', 120),
('Werkstatt 44', 'Torstrasse 44', 'Berlin', 60),
('Altes Lichtspielhaus', 'Seestrasse 8', 'Potsdam', 80),
('Lernraum Nord', 'Nordring 21', 'Berlin', 24),
('Stadtpark Open Air', 'Parkallee 1', 'Hamburg', 300);

INSERT INTO Organizers (organizer_name, email, phone) VALUES
('DataMinds Events', 'team@dataminds.example', '+49 30 5550201'),
('Kultur Verein Havel', 'info@kvhavel.example', NULL),
('Founders Hub', 'hello@foundershub.example', '+49 30 5550203'),
('City Food Crew', 'office@cityfood.example', '+49 40 5550204');

INSERT INTO Categories (category_name, description) VALUES
('Conference', 'Talks and panels over one or more days'),
('Workshop', 'Small groups, practical work'),
('Culture', 'Film, music and art'),
('Networking', 'Meeting people from one industry'),
('Festival', 'Large outdoor event'),
('Sports', 'Tournaments and runs');

INSERT INTO Speakers (first_name, last_name, email, company) VALUES
('Ingrid', 'Maurer', 'ingrid.maurer@speakers.example', 'Nordlicht Analytics'),
('Rafael', 'Ortega', 'rafael.ortega@speakers.example', 'Ortega Studio'),
('Chiara', 'Bianchi', 'chiara.bianchi@speakers.example', 'BrightAd'),
('Samuel', 'Okoye', 'samuel.okoye@speakers.example', 'Okoye Ventures'),
('Lena', 'Wolff', 'lena.wolff@speakers.example', NULL),
('Henrik', 'Dahl', 'henrik.dahl@speakers.example', 'Cloudvik'),
('Zeynep', 'Arslan', 'zeynep.arslan@speakers.example', 'BrightAd');

INSERT INTO Participants (first_name, last_name, email, phone, city) VALUES
('Julia', 'Brandt', 'julia.brandt@example.com', '+49 30 5550300', 'Berlin'),
('Marco', 'Ricci', 'marco.ricci@example.com', '+49 30 5550301', 'Berlin'),
('Anna', 'Schmitt', 'anna.schmitt@example.com', '+49 30 5550302', 'Potsdam'),
('David', 'Cohen', 'david.cohen@example.com', NULL, 'Berlin'),
('Priya', 'Nair', 'priya.nair@example.com', '+49 30 5550304', 'Hamburg'),
('Felix', 'Arnold', 'felix.arnold@example.com', '+49 30 5550305', 'Berlin'),
('Nina', 'Horvat', 'nina.horvat@example.com', '+49 30 5550306', 'Leipzig'),
('Karim', 'Aziz', 'karim.aziz@example.com', '+49 30 5550307', 'Berlin'),
('Laura', 'Pohl', 'laura.pohl@example.com', NULL, 'Potsdam'),
('Simon', 'Keller', 'simon.keller@example.com', '+49 30 5550309', 'Hamburg'),
('Elif', 'Yildiz', 'elif.yildiz@example.com', '+49 30 5550310', 'Berlin'),
('Oskar', 'Lindner', 'oskar.lindner@example.com', '+49 30 5550311', 'Leipzig'),
('Grace', 'Murphy', 'grace.murphy@example.com', '+49 30 5550312', 'Berlin'),
('Tim', 'Vogt', 'tim.vogt@example.com', NULL, NULL),
('Maria', 'Santos', 'maria.santos@example.com', '+49 30 5550314', 'Potsdam'),
('Jan', 'Kowalski', 'jan.kowalski@example.com', '+49 30 5550315', 'Berlin'),
('Sophie', 'Ebert', 'sophie.ebert@example.com', NULL, 'Hamburg'),
('Leon', 'Fuchs', 'leon.fuchs@example.com', '+49 30 5550317', 'Berlin');

INSERT INTO Events (title, start_date, end_date, event_status, category_id, venue_id, organizer_id) VALUES
('Berlin Data Summit 2026', '2026-10-08', '2026-10-09', 'Completed', 1, 1, 1),
('Introduction to SQL Workshop', '2026-10-24', '2026-10-24', 'Completed', 2, 4, 1),
('Indie Film Night', '2026-11-14', '2026-11-14', 'Completed', 3, 3, 2),
('Startup Pitch Evening', '2026-11-26', '2026-11-26', 'Completed', 4, 2, 3),
('Winter Jazz Concert', '2026-12-12', '2026-12-12', 'Completed', 3, 3, 2),
('AI in Marketing Conference', '2027-01-21', '2027-01-22', 'Scheduled', 1, 1, 1),
('Photography Basics Workshop', '2027-01-30', '2027-01-30', 'Scheduled', 2, 4, 2),
('Street Food Festival', '2027-02-13', '2027-02-13', 'Cancelled', 5, 5, 4),
('Tech Career Fair', '2027-02-25', '2027-02-25', 'Scheduled', 4, 2, 3);

INSERT INTO Sessions (event_id, session_title, start_time, end_time) VALUES
(1, 'Opening Keynote: Data in Everyday Life', '2026-10-08 09:30:00', '2026-10-08 10:30:00'),
(1, 'Building Clean Data Pipelines', '2026-10-08 11:00:00', '2026-10-08 12:30:00'),
(1, 'Panel: Jobs in Data', '2026-10-09 10:00:00', '2026-10-09 11:30:00'),
(2, 'Tables, Keys and Joins', '2026-10-24 10:00:00', '2026-10-24 13:00:00'),
(2, 'Practice Session', '2026-10-24 14:00:00', '2026-10-24 16:00:00'),
(3, 'Short Films and Director Talk', '2026-11-14 19:00:00', '2026-11-14 22:00:00'),
(4, 'Pitch Round', '2026-11-26 18:00:00', '2026-11-26 20:00:00'),
(6, 'Opening: Ads Written by Machines', '2027-01-21 09:30:00', '2027-01-21 10:30:00'),
(6, 'Measuring What Works', '2027-01-21 11:00:00', '2027-01-21 12:30:00'),
(6, 'Panel: Trust and Transparency', '2027-01-22 10:00:00', '2027-01-22 11:30:00'),
(7, 'Light, Lens and Composition', '2027-01-30 10:00:00', '2027-01-30 15:00:00'),
(9, 'CV Check and Open Interviews', '2027-02-25 12:00:00', '2027-02-25 17:00:00');

INSERT INTO Session_Speakers (session_id, speaker_id, speaker_role) VALUES
(1, 1, 'Speaker'),
(2, 6, 'Speaker'),
(3, 1, 'Moderator'),
(3, 4, 'Panelist'),
(3, 6, 'Panelist'),
(4, 1, 'Speaker'),
(5, 1, 'Speaker'),
(6, 2, 'Speaker'),
(7, 4, 'Moderator'),
(8, 3, 'Speaker'),
(9, 7, 'Speaker'),
(10, 3, 'Panelist'),
(10, 1, 'Moderator'),
(10, 7, 'Panelist'),
(11, 2, 'Speaker');

-- tickets_left is not listed: a trigger sets it to tickets_total
INSERT INTO Ticket_Types (event_id, type_name, price, tickets_total) VALUES
(1, 'Standard', 149.0, 20),
(1, 'Student', 59.0, 10),
(1, 'VIP', 299.0, 4),
(2, 'Standard', 45.0, 10),
(3, 'Standard', 12.5, 15),
(3, 'Reduced', 8.0, 10),
(4, 'Free Entry', 0.0, 20),
(5, 'Standard', 24.0, 15),
(5, 'Front Row', 39.0, 5),
(6, 'Early Bird', 99.0, 6),
(6, 'Standard', 169.0, 20),
(6, 'Student', 69.0, 8),
(7, 'Standard', 75.0, 5),
(8, 'Day Ticket', 15.0, 40),
(9, 'Free Entry', 0.0, 30);

INSERT INTO Registrations (participant_id, ticket_type_id, registration_date, price_paid, registration_status) VALUES
(9, 1, '2026-09-01', 149.0, 'Confirmed'),
(8, 2, '2026-09-04', 59.0, 'Confirmed'),
(13, 1, '2026-09-05', 149.0, 'Cancelled'),
(12, 1, '2026-09-08', 149.0, 'Confirmed'),
(6, 3, '2026-09-13', 299.0, 'Confirmed'),
(11, 2, '2026-09-13', 59.0, 'Confirmed'),
(1, 4, '2026-09-18', 45.0, 'Confirmed'),
(16, 1, '2026-09-21', 149.0, 'Confirmed'),
(7, 4, '2026-09-22', 45.0, 'Confirmed'),
(13, 4, '2026-09-22', 45.0, 'Confirmed'),
(15, 4, '2026-09-22', 45.0, 'Confirmed'),
(17, 2, '2026-09-22', 59.0, 'Confirmed'),
(14, 1, '2026-09-28', 149.0, 'Confirmed'),
(1, 2, '2026-10-02', 59.0, 'Confirmed'),
(4, 3, '2026-10-04', 299.0, 'Confirmed'),
(3, 5, '2026-10-06', 12.5, 'Confirmed'),
(3, 4, '2026-10-12', 45.0, 'Confirmed'),
(14, 6, '2026-10-14', 8.0, 'Confirmed'),
(6, 6, '2026-10-15', 8.0, 'Confirmed'),
(17, 5, '2026-10-16', 12.5, 'Confirmed'),
(4, 5, '2026-10-17', 12.5, 'Cancelled'),
(1, 5, '2026-10-18', 12.5, 'Confirmed'),
(3, 7, '2026-10-21', 0.0, 'Confirmed'),
(10, 6, '2026-10-21', 8.0, 'Confirmed'),
(5, 4, '2026-10-23', 45.0, 'Confirmed'),
(16, 4, '2026-10-23', 45.0, 'Confirmed'),
(15, 5, '2026-10-24', 12.5, 'Confirmed'),
(1, 7, '2026-10-28', 0.0, 'Confirmed'),
(12, 5, '2026-10-28', 12.5, 'Confirmed'),
(13, 5, '2026-10-29', 12.5, 'Confirmed'),
(5, 6, '2026-10-31', 8.0, 'Confirmed'),
(1, 8, '2026-11-02', 24.0, 'Confirmed'),
(17, 8, '2026-11-04', 24.0, 'Confirmed'),
(11, 7, '2026-11-05', 0.0, 'Confirmed'),
(14, 7, '2026-11-05', 0.0, 'Confirmed'),
(13, 7, '2026-11-06', 0.0, 'Confirmed'),
(5, 7, '2026-11-08', 0.0, 'Confirmed'),
(11, 9, '2026-11-09', 39.0, 'Confirmed'),
(7, 9, '2026-11-13', 39.0, 'Confirmed'),
(9, 9, '2026-11-14', 39.0, 'Confirmed'),
(6, 7, '2026-11-16', 0.0, 'Confirmed'),
(10, 7, '2026-11-16', 0.0, 'Confirmed'),
(12, 7, '2026-11-16', 0.0, 'Confirmed'),
(10, 14, '2026-11-21', 15.0, 'Cancelled'),
(15, 10, '2026-11-21', 99.0, 'Confirmed'),
(8, 14, '2026-11-22', 15.0, 'Cancelled'),
(9, 10, '2026-11-22', 99.0, 'Confirmed'),
(11, 13, '2026-11-22', 75.0, 'Confirmed'),
(13, 12, '2026-11-24', 69.0, 'Confirmed'),
(3, 13, '2026-11-25', 75.0, 'Confirmed'),
(6, 8, '2026-11-25', 24.0, 'Confirmed'),
(2, 8, '2026-11-26', 24.0, 'Confirmed'),
(16, 10, '2026-11-26', 99.0, 'Confirmed'),
(8, 10, '2026-11-29', 99.0, 'Confirmed'),
(9, 13, '2026-11-29', 75.0, 'Confirmed'),
(7, 12, '2026-11-30', 69.0, 'Confirmed'),
(12, 8, '2026-11-30', 24.0, 'Confirmed'),
(14, 10, '2026-11-30', 99.0, 'Confirmed'),
(2, 12, '2026-12-01', 69.0, 'Confirmed'),
(6, 10, '2026-12-03', 99.0, 'Confirmed'),
(5, 11, '2026-12-06', 169.0, 'Confirmed'),
(3, 14, '2026-12-09', 15.0, 'Cancelled'),
(5, 8, '2026-12-09', 24.0, 'Confirmed'),
(17, 11, '2026-12-09', 169.0, 'Confirmed'),
(6, 13, '2026-12-10', 75.0, 'Confirmed'),
(14, 9, '2026-12-11', 39.0, 'Confirmed'),
(5, 14, '2026-12-13', 15.0, 'Cancelled'),
(5, 13, '2026-12-15', 75.0, 'Confirmed');

-- One payment for every ticket that was not free
INSERT INTO Payments (registration_id, payment_type, payment_method, payment_date, amount)
SELECT registration_id, 'Payment',
       ELT(1 + MOD(registration_id, 3), 'Credit Card', 'PayPal', 'Bank Transfer'),
       registration_date, price_paid
FROM Registrations
WHERE price_paid > 0;

-- One refund for every cancelled ticket, three days after the purchase
INSERT INTO Payments (registration_id, payment_type, payment_method, payment_date, amount)
SELECT r.registration_id, 'Refund', p.payment_method,
       DATE_ADD(r.registration_date, INTERVAL 3 DAY), p.amount
FROM Registrations r
INNER JOIN Payments p ON r.registration_id = p.registration_id
WHERE r.registration_status = 'Cancelled' AND p.payment_type = 'Payment';

INSERT INTO Feedback (registration_id, rating, feedback_text) VALUES
(1, 4, 'Good speakers'),
(2, 4, NULL),
(5, 4, 'Good speakers'),
(6, 4, 'Good speakers'),
(8, 5, 'Learned a lot'),
(11, 5, 'Great organisation'),
(12, 4, 'Good speakers'),
(13, 4, NULL),
(14, 4, 'Good speakers'),
(16, 3, NULL),
(17, 5, NULL),
(18, 4, 'Good speakers'),
(19, 5, 'Learned a lot'),
(22, 3, 'Too crowded'),
(23, 2, 'Started late'),
(24, 3, 'Too crowded'),
(26, 4, 'Nice atmosphere'),
(27, 3, NULL),
(30, 3, 'Too crowded'),
(32, 4, NULL),
(33, 5, NULL),
(34, 4, 'Nice atmosphere'),
(36, 2, 'Started late'),
(39, 5, NULL),
(42, 4, 'Good speakers'),
(43, 2, 'Started late'),
(51, 5, NULL),
(52, 4, 'Nice atmosphere'),
(63, 4, 'Nice atmosphere');

SELECT 'Events' AS table_name, COUNT(*) AS row_count FROM Events
UNION ALL SELECT 'Sessions', COUNT(*) FROM Sessions
UNION ALL SELECT 'Speakers', COUNT(*) FROM Speakers
UNION ALL SELECT 'Ticket_Types', COUNT(*) FROM Ticket_Types
UNION ALL SELECT 'Participants', COUNT(*) FROM Participants
UNION ALL SELECT 'Registrations', COUNT(*) FROM Registrations
UNION ALL SELECT 'Payments', COUNT(*) FROM Payments
UNION ALL SELECT 'Feedback', COUNT(*) FROM Feedback;
