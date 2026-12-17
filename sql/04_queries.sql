/* ---------------------------------------------------------------
   EVENT MANAGEMENT SYSTEM - Step 4: queries
   Sorted by who would ask the question. Read-only.
   --------------------------------------------------------------- */
USE event_management_db;

/* ===== PART A: WHAT A PARTICIPANT WANTS TO KNOW ===== */

-- A1: Upcoming events with venue and city
SELECT e.title, e.start_date, v.venue_name, v.city
FROM Events e
INNER JOIN Venues v ON e.venue_id = v.venue_id
WHERE e.event_status = 'Scheduled'
ORDER BY e.start_date;

-- A2: Tickets I can still buy for less than 100 euros
SELECT e.title, tt.type_name, tt.price, tt.tickets_left
FROM Ticket_Types tt
INNER JOIN Events e ON tt.event_id = e.event_id
WHERE e.event_status = 'Scheduled' AND tt.price < 100 AND tt.tickets_left > 0
ORDER BY tt.price;

-- A3: Find events by a word in the title
SELECT event_id, title FROM Events WHERE title LIKE '%Workshop%';

-- A4: Programme of the AI in Marketing Conference (stored procedure)
CALL GetEventProgramme(6);

-- A5: Different cities that have a venue
SELECT DISTINCT city FROM Venues ORDER BY city;

/* ===== PART B: WHAT AN ORGANIZER WANTS TO KNOW ===== */

-- B1: Tickets sold and income per event (view)
SELECT title, tickets_sold, tickets_total, sold_percent, income
FROM vw_event_sales
ORDER BY income DESC;

-- B2: Guest list of the Photography Basics Workshop
SELECT r.registration_id, UPPER(p.last_name) AS last_name, p.first_name,
       COALESCE(p.phone, 'no phone') AS phone
FROM Registrations r
INNER JOIN Participants p  ON r.participant_id = p.participant_id
INNER JOIN Ticket_Types tt ON r.ticket_type_id = tt.ticket_type_id
WHERE tt.event_id = 7 AND r.registration_status = 'Confirmed'
ORDER BY p.last_name;

-- B3: Traffic light for ticket sales of scheduled events (CASE)
SELECT e.title, tt.type_name, tt.tickets_left,
       CASE
           WHEN tt.tickets_left = 0 THEN 'SOLD OUT'
           WHEN tt.tickets_left <= tt.tickets_total * 0.7 THEN 'SELLING WELL'
           ELSE 'NEEDS PROMOTION'
       END AS sales_status
FROM Ticket_Types tt
INNER JOIN Events e ON tt.event_id = e.event_id
WHERE e.event_status = 'Scheduled'
ORDER BY tt.tickets_left;

-- B4: Average rating of completed events with at least 2 answers (HAVING)
SELECT e.title, COUNT(f.registration_id) AS answers, ROUND(AVG(f.rating), 2) AS avg_rating
FROM Events e
INNER JOIN Ticket_Types tt ON e.event_id = tt.event_id
INNER JOIN Registrations r ON tt.ticket_type_id = r.ticket_type_id
INNER JOIN Feedback f      ON r.registration_id = f.registration_id
GROUP BY e.event_id, e.title
HAVING COUNT(f.registration_id) >= 2
ORDER BY avg_rating DESC;

-- B5: How many days before the event do people buy? (DATEDIFF)
SELECT e.title,
       ROUND(AVG(DATEDIFF(e.start_date, r.registration_date)), 1) AS avg_days_before,
       MIN(DATEDIFF(e.start_date, r.registration_date))           AS last_minute
FROM Registrations r
INNER JOIN Ticket_Types tt ON r.ticket_type_id = tt.ticket_type_id
INNER JOIN Events e        ON tt.event_id = e.event_id
GROUP BY e.event_id, e.title
ORDER BY avg_days_before DESC;

-- B6: Speakers and their number of sessions, also speakers with none (LEFT JOIN)
SELECT CONCAT(sp.first_name, ' ', sp.last_name) AS speaker,
       COALESCE(sp.company, 'independent') AS company,
       COUNT(ss.session_id) AS sessions
FROM Speakers sp
LEFT JOIN Session_Speakers ss ON sp.speaker_id = ss.speaker_id
GROUP BY sp.speaker_id, sp.first_name, sp.last_name, sp.company
ORDER BY sessions DESC, speaker;

/* ===== PART C: WHAT THE MANAGEMENT WANTS TO KNOW ===== */

-- C1: Payments, refunds and net income per month
SELECT DATE_FORMAT(payment_date, '%Y-%m') AS pay_month,
       SUM(IF(payment_type = 'Payment', amount, 0)) AS paid,
       SUM(IF(payment_type = 'Refund',  amount, 0)) AS refunded,
       SUM(IF(payment_type = 'Payment', amount, -amount)) AS net
FROM Payments
GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
ORDER BY pay_month;

-- C2: Categories without any event (RIGHT JOIN)
SELECT c.category_name
FROM Events e
RIGHT JOIN Categories c ON e.category_id = c.category_id
WHERE e.event_id IS NULL;

-- C3: Pairs of events at the same venue (SELF JOIN)
SELECT v.venue_name, a.title AS first_event, b.title AS later_event,
       DATEDIFF(b.start_date, a.end_date) AS days_between
FROM Events a
INNER JOIN Events b ON a.venue_id = b.venue_id AND a.start_date < b.start_date
INNER JOIN Venues v ON a.venue_id = v.venue_id
ORDER BY days_between;

-- C4: Category and city combinations where we have no event yet
--     (CROSS JOIN builds all combinations, NOT EXISTS removes the used ones)
SELECT c.category_name, x.city
FROM Categories c
CROSS JOIN (SELECT DISTINCT city FROM Venues) x
WHERE c.category_name IN ('Conference', 'Workshop')
  AND NOT EXISTS (SELECT 1 FROM Events e
                  INNER JOIN Venues v ON e.venue_id = v.venue_id
                  WHERE e.category_id = c.category_id AND v.city = x.city)
ORDER BY c.category_name, x.city;

-- C5: Best customers, ranked by money spent (CTE and window function)
WITH spending AS (
    SELECT r.participant_id, SUM(vi.net_income) AS total_spent
    FROM Registrations r
    INNER JOIN vw_registration_income vi ON r.registration_id = vi.registration_id
    GROUP BY r.participant_id
)
SELECT RANK() OVER (ORDER BY s.total_spent DESC) AS position,
       CONCAT(p.first_name, ' ', p.last_name) AS participant, s.total_spent
FROM spending s
INNER JOIN Participants p ON s.participant_id = p.participant_id
ORDER BY position
LIMIT 5;

-- C6: Participants who spent more than the average participant (nested subquery)
SELECT CONCAT(p.first_name, ' ', p.last_name) AS participant, SUM(vi.net_income) AS spent
FROM Participants p
INNER JOIN Registrations r            ON p.participant_id = r.participant_id
INNER JOIN vw_registration_income vi  ON r.registration_id = vi.registration_id
GROUP BY p.participant_id, p.first_name, p.last_name
HAVING SUM(vi.net_income) > (
    SELECT AVG(per_person.spent)
    FROM (SELECT r2.participant_id, SUM(v2.net_income) AS spent
          FROM Registrations r2
          INNER JOIN vw_registration_income v2 ON r2.registration_id = v2.registration_id
          GROUP BY r2.participant_id) per_person)
ORDER BY spent DESC;

-- C7: People we can contact: participants who never registered, and speakers (UNION)
SELECT CONCAT(p.first_name, ' ', p.last_name) AS person, p.email, 'Never registered' AS reason
FROM Participants p
WHERE p.participant_id NOT IN (SELECT participant_id FROM Registrations)
UNION
SELECT CONCAT(first_name, ' ', last_name), email, 'Speaker without session'
FROM Speakers
WHERE speaker_id NOT IN (SELECT speaker_id FROM Session_Speakers);

/* ===== PART D: DATA CHECKS ===== */

-- D1: tickets_left must equal tickets_total minus confirmed registrations.
--     Expected result: no rows
SELECT tt.ticket_type_id, tt.tickets_left,
       tt.tickets_total - COUNT(r.registration_id) AS expected_left
FROM Ticket_Types tt
LEFT JOIN Registrations r ON tt.ticket_type_id = r.ticket_type_id
                         AND r.registration_status = 'Confirmed'
GROUP BY tt.ticket_type_id, tt.tickets_left, tt.tickets_total
HAVING tt.tickets_left <> expected_left;
