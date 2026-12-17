/* ---------------------------------------------------------------
   EVENT MANAGEMENT SYSTEM - Step 2: triggers, procedures, views
   Run after step 1 and before the sample data.
   --------------------------------------------------------------- */
USE event_management_db;

DELIMITER $$

/* ===== EVENTS: one venue cannot host two events at once ===== */
CREATE PROCEDURE CheckVenueIsFree(IN p_event INT, IN p_venue INT, IN p_start DATE, IN p_end DATE)
BEGIN
    -- Two periods overlap if each one starts before the other one ends
    IF EXISTS (SELECT 1 FROM Events
               WHERE venue_id = p_venue
                 AND event_status <> 'Cancelled'
                 AND (p_event IS NULL OR event_id <> p_event)
                 AND start_date <= p_end AND end_date >= p_start) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Venue is already booked on these dates';
    END IF;
END $$

CREATE TRIGGER events_before_insert BEFORE INSERT ON Events
FOR EACH ROW
BEGIN
    IF NEW.event_status <> 'Cancelled' THEN
        CALL CheckVenueIsFree(NULL, NEW.venue_id, NEW.start_date, NEW.end_date);
    END IF;
END $$

CREATE TRIGGER events_before_update BEFORE UPDATE ON Events
FOR EACH ROW
BEGIN
    IF NEW.event_status <> 'Cancelled' THEN
        CALL CheckVenueIsFree(NEW.event_id, NEW.venue_id, NEW.start_date, NEW.end_date);
    END IF;
    IF NEW.venue_id <> OLD.venue_id AND
       (SELECT COALESCE(SUM(tickets_total), 0) FROM Ticket_Types WHERE event_id = NEW.event_id)
       > (SELECT capacity FROM Venues WHERE venue_id = NEW.venue_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'New venue is too small for the tickets on sale';
    END IF;
END $$

/* ===== SESSIONS and SPEAKERS ===== */
CREATE TRIGGER sessions_before_insert BEFORE INSERT ON Sessions
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Events
                   WHERE event_id = NEW.event_id
                     AND DATE(NEW.start_time) >= start_date
                     AND DATE(NEW.end_time)   <= end_date) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Session is outside the event dates';
    END IF;
END $$

CREATE TRIGGER session_speakers_before_insert BEFORE INSERT ON Session_Speakers
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1
               FROM Session_Speakers ss
               INNER JOIN Sessions booked ON ss.session_id = booked.session_id
               INNER JOIN Sessions wanted ON wanted.session_id = NEW.session_id
               WHERE ss.speaker_id = NEW.speaker_id
                 AND booked.start_time < wanted.end_time
                 AND booked.end_time   > wanted.start_time) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Speaker already has a session at this time';
    END IF;
END $$

/* ===== TICKETS: stock, venue capacity, price history ===== */
CREATE TRIGGER ticket_types_before_insert BEFORE INSERT ON Ticket_Types
FOR EACH ROW
BEGIN
    SET NEW.tickets_left = NEW.tickets_total;
    IF NEW.tickets_total + (SELECT COALESCE(SUM(tickets_total), 0)
                            FROM Ticket_Types WHERE event_id = NEW.event_id)
       > (SELECT v.capacity FROM Events e
          INNER JOIN Venues v ON e.venue_id = v.venue_id
          WHERE e.event_id = NEW.event_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'More tickets than seats in the venue';
    END IF;
END $$

CREATE TRIGGER ticket_types_before_update BEFORE UPDATE ON Ticket_Types
FOR EACH ROW
BEGIN
    IF NEW.tickets_total <> OLD.tickets_total THEN
        SET NEW.tickets_left = OLD.tickets_left + (NEW.tickets_total - OLD.tickets_total);
        IF NEW.tickets_total + (SELECT COALESCE(SUM(tickets_total), 0) FROM Ticket_Types
                                WHERE event_id = NEW.event_id
                                  AND ticket_type_id <> NEW.ticket_type_id)
           > (SELECT v.capacity FROM Events e
              INNER JOIN Venues v ON e.venue_id = v.venue_id
              WHERE e.event_id = NEW.event_id) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'More tickets than seats in the venue';
        END IF;
    END IF;
END $$

CREATE TRIGGER ticket_types_after_update AFTER UPDATE ON Ticket_Types
FOR EACH ROW
BEGIN
    IF NEW.price <> OLD.price THEN
        INSERT INTO Ticket_Price_Log (ticket_type_id, old_price, new_price)
        VALUES (NEW.ticket_type_id, OLD.price, NEW.price);
    END IF;
END $$

/* ===== REGISTRATIONS: take a ticket, give a ticket back ===== */
CREATE TRIGGER registrations_before_insert BEFORE INSERT ON Registrations
FOR EACH ROW
BEGIN
    IF NEW.registration_status = 'Confirmed' THEN
        IF EXISTS (SELECT 1
                   FROM Registrations r
                   INNER JOIN Ticket_Types held   ON r.ticket_type_id = held.ticket_type_id
                   INNER JOIN Ticket_Types wanted ON wanted.ticket_type_id = NEW.ticket_type_id
                   WHERE r.participant_id = NEW.participant_id
                     AND r.registration_status = 'Confirmed'
                     AND held.event_id = wanted.event_id) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Participant already has a ticket for this event';
        END IF;

        -- The condition tickets_left > 0 is part of the UPDATE itself,
        -- so two buyers can never both get the last ticket
        UPDATE Ticket_Types SET tickets_left = tickets_left - 1
        WHERE ticket_type_id = NEW.ticket_type_id AND tickets_left > 0;
        IF ROW_COUNT() = 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This ticket type is sold out';
        END IF;
    END IF;
END $$

CREATE TRIGGER registrations_before_update BEFORE UPDATE ON Registrations
FOR EACH ROW
BEGIN
    IF OLD.registration_status = 'Cancelled' AND NEW.registration_status = 'Confirmed' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A cancelled ticket cannot be reactivated, please register again';
    END IF;
    IF NEW.ticket_type_id <> OLD.ticket_type_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ticket type cannot be changed, please cancel and register again';
    END IF;
END $$

CREATE TRIGGER registrations_after_update AFTER UPDATE ON Registrations
FOR EACH ROW
BEGIN
    IF OLD.registration_status = 'Confirmed' AND NEW.registration_status = 'Cancelled' THEN
        UPDATE Ticket_Types SET tickets_left = tickets_left + 1
        WHERE ticket_type_id = NEW.ticket_type_id;
    END IF;
END $$

CREATE TRIGGER registrations_after_delete AFTER DELETE ON Registrations
FOR EACH ROW
BEGIN
    IF OLD.registration_status = 'Confirmed' THEN
        UPDATE Ticket_Types SET tickets_left = tickets_left + 1
        WHERE ticket_type_id = OLD.ticket_type_id;
    END IF;
END $$

CREATE TRIGGER feedback_before_insert BEFORE INSERT ON Feedback
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1
                   FROM Registrations r
                   INNER JOIN Ticket_Types tt ON r.ticket_type_id = tt.ticket_type_id
                   INNER JOIN Events e        ON tt.event_id = e.event_id
                   WHERE r.registration_id = NEW.registration_id
                     AND r.registration_status = 'Confirmed'
                     AND e.event_status = 'Completed') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Feedback is only possible after attending a completed event';
    END IF;
END $$

/* ===== STORED PROCEDURES ===== */

-- Registers a participant and stores the payment. Both or nothing.
CREATE PROCEDURE RegisterParticipant(
    IN  p_participant_id INT,
    IN  p_ticket_type_id INT,
    IN  p_method         VARCHAR(20),
    OUT p_registration_id INT)
BEGIN
    DECLARE v_price  DECIMAL(8, 2);
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_registration_id = NULL;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT tt.price, e.event_status INTO v_price, v_status
    FROM Ticket_Types tt
    INNER JOIN Events e ON tt.event_id = e.event_id
    WHERE tt.ticket_type_id = p_ticket_type_id;

    IF v_status IS NULL OR v_status <> 'Scheduled' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Registration is closed for this event';
    END IF;

    INSERT INTO Registrations (participant_id, ticket_type_id, registration_date, price_paid)
    VALUES (p_participant_id, p_ticket_type_id, CURDATE(), v_price);
    SET p_registration_id = LAST_INSERT_ID();

    IF v_price > 0 THEN            -- free tickets need no payment
        INSERT INTO Payments (registration_id, payment_type, payment_method, payment_date, amount)
        VALUES (p_registration_id, 'Payment', p_method, CURDATE(), v_price);
    END IF;

    COMMIT;
END $$

-- Cancels a ticket and refunds the money if something was paid
CREATE PROCEDURE CancelRegistration(IN p_registration_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT registration_status INTO v_status
    FROM Registrations WHERE registration_id = p_registration_id FOR UPDATE;

    IF v_status IS NULL OR v_status <> 'Confirmed' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No confirmed registration with this number';
    END IF;

    UPDATE Registrations SET registration_status = 'Cancelled'
    WHERE registration_id = p_registration_id;

    INSERT INTO Payments (registration_id, payment_type, payment_method, payment_date, amount)
    SELECT registration_id, 'Refund', payment_method, CURDATE(), amount
    FROM Payments
    WHERE registration_id = p_registration_id AND payment_type = 'Payment';

    COMMIT;
END $$

-- Programme of one event with all speakers of each session in one cell
CREATE PROCEDURE GetEventProgramme(IN p_event_id INT)
BEGIN
    SELECT DATE_FORMAT(s.start_time, '%d.%m. %H:%i') AS starts,
           DATE_FORMAT(s.end_time, '%H:%i')          AS ends,
           s.session_title,
           GROUP_CONCAT(CONCAT(sp.first_name, ' ', sp.last_name)
                        ORDER BY sp.last_name SEPARATOR ', ') AS speakers
    FROM Sessions s
    LEFT JOIN Session_Speakers ss ON s.session_id = ss.session_id
    LEFT JOIN Speakers sp         ON ss.speaker_id = sp.speaker_id
    WHERE s.event_id = p_event_id
    GROUP BY s.session_id, s.start_time, s.end_time, s.session_title
    ORDER BY s.start_time;
END $$

DELIMITER ;

/* ===== VIEWS ===== */

-- Money that was really kept: payments minus refunds
CREATE VIEW vw_registration_income AS
SELECT r.registration_id, r.ticket_type_id,
       COALESCE(SUM(CASE WHEN p.payment_type = 'Payment' THEN p.amount
                         WHEN p.payment_type = 'Refund'  THEN -p.amount END), 0) AS net_income
FROM Registrations r
LEFT JOIN Payments p ON r.registration_id = p.registration_id
GROUP BY r.registration_id, r.ticket_type_id;

-- Tickets and income per event. Each number has its own subquery,
-- because joining both in one step would count tickets_total many times
CREATE VIEW vw_event_sales AS
SELECT e.event_id, e.title, e.event_status,
       t.tickets_total,
       t.tickets_total - t.tickets_left AS tickets_sold,
       ROUND(100 * (t.tickets_total - t.tickets_left) / t.tickets_total, 1) AS sold_percent,
       COALESCE(i.income, 0) AS income
FROM Events e
INNER JOIN (SELECT event_id, SUM(tickets_total) AS tickets_total, SUM(tickets_left) AS tickets_left
            FROM Ticket_Types GROUP BY event_id) t ON e.event_id = t.event_id
LEFT JOIN (SELECT tt.event_id, SUM(vi.net_income) AS income
           FROM vw_registration_income vi
           INNER JOIN Ticket_Types tt ON vi.ticket_type_id = tt.ticket_type_id
           GROUP BY tt.event_id) i ON e.event_id = i.event_id;
