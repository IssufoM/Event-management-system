/* ---------------------------------------------------------------
   EVENT MANAGEMENT SYSTEM - Step 1: schema and tables
   Run first. Any existing event_management_db is dropped.
   --------------------------------------------------------------- */
DROP SCHEMA IF EXISTS event_management_db;
CREATE SCHEMA event_management_db;
USE event_management_db;

-- Independent tables first (no foreign keys)
CREATE TABLE Venues (
    venue_id   INT AUTO_INCREMENT PRIMARY KEY,
    venue_name VARCHAR(100) NOT NULL,
    street     VARCHAR(100) NOT NULL,
    city       VARCHAR(50)  NOT NULL,
    capacity   INT          NOT NULL,
    CONSTRAINT uq_venue          UNIQUE (venue_name, city),
    CONSTRAINT chk_venue_capacity CHECK (capacity > 0)
);

CREATE TABLE Organizers (
    organizer_id   INT AUTO_INCREMENT PRIMARY KEY,
    organizer_name VARCHAR(100) NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    phone          VARCHAR(25)
);

CREATE TABLE Categories (
    category_id   INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50)  NOT NULL UNIQUE,
    description   VARCHAR(200)
);

CREATE TABLE Speakers (
    speaker_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50)  NOT NULL,
    last_name  VARCHAR(50)  NOT NULL,
    email      VARCHAR(100) NOT NULL UNIQUE,
    company    VARCHAR(100)
);

CREATE TABLE Participants (
    participant_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name     VARCHAR(50)  NOT NULL,
    last_name      VARCHAR(50)  NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    phone          VARCHAR(25),
    city           VARCHAR(50)
);

-- An event has one category, one venue and one organizer (1:M each)
CREATE TABLE Events (
    event_id     INT AUTO_INCREMENT PRIMARY KEY,
    title        VARCHAR(150) NOT NULL,
    start_date   DATE         NOT NULL,
    end_date     DATE         NOT NULL,
    event_status ENUM('Scheduled','Completed','Cancelled') NOT NULL DEFAULT 'Scheduled',
    category_id  INT          NOT NULL,
    venue_id     INT          NOT NULL,
    organizer_id INT          NOT NULL,
    CONSTRAINT chk_event_dates CHECK (end_date >= start_date),
    CONSTRAINT fk_event_category  FOREIGN KEY (category_id)  REFERENCES Categories(category_id),
    CONSTRAINT fk_event_venue     FOREIGN KEY (venue_id)     REFERENCES Venues(venue_id),
    CONSTRAINT fk_event_organizer FOREIGN KEY (organizer_id) REFERENCES Organizers(organizer_id)
);

-- The programme of an event. Sessions cannot exist without their event
CREATE TABLE Sessions (
    session_id    INT AUTO_INCREMENT PRIMARY KEY,
    event_id      INT          NOT NULL,
    session_title VARCHAR(150) NOT NULL,
    start_time    DATETIME     NOT NULL,
    end_time      DATETIME     NOT NULL,
    CONSTRAINT chk_session_times CHECK (end_time > start_time),
    CONSTRAINT fk_session_event FOREIGN KEY (event_id)
        REFERENCES Events(event_id) ON DELETE CASCADE
);

-- M:M between Sessions and Speakers
CREATE TABLE Session_Speakers (
    session_id   INT NOT NULL,
    speaker_id   INT NOT NULL,
    speaker_role ENUM('Speaker','Moderator','Panelist') NOT NULL DEFAULT 'Speaker',
    PRIMARY KEY (session_id, speaker_id),
    CONSTRAINT fk_ss_session FOREIGN KEY (session_id)
        REFERENCES Sessions(session_id) ON DELETE CASCADE,
    CONSTRAINT fk_ss_speaker FOREIGN KEY (speaker_id) REFERENCES Speakers(speaker_id)
);

-- tickets_left is kept correct by triggers (see step 2)
CREATE TABLE Ticket_Types (
    ticket_type_id INT AUTO_INCREMENT PRIMARY KEY,
    event_id       INT           NOT NULL,
    type_name      VARCHAR(50)   NOT NULL,
    price          DECIMAL(8, 2) NOT NULL,
    tickets_total  INT           NOT NULL,
    tickets_left   INT           NOT NULL DEFAULT 0,
    CONSTRAINT uq_ticket_type    UNIQUE (event_id, type_name),
    CONSTRAINT chk_ticket_price  CHECK (price >= 0),
    CONSTRAINT chk_tickets_left  CHECK (tickets_left BETWEEN 0 AND tickets_total),
    CONSTRAINT fk_ticket_event   FOREIGN KEY (event_id) REFERENCES Events(event_id)
);

-- M:M between Participants and Ticket_Types. One row = one ticket.
-- The event is NOT stored here: it already follows from the ticket type
CREATE TABLE Registrations (
    registration_id     INT AUTO_INCREMENT PRIMARY KEY,
    participant_id      INT           NOT NULL,
    ticket_type_id      INT           NOT NULL,
    registration_date   DATE          NOT NULL,
    price_paid          DECIMAL(8, 2) NOT NULL,
    registration_status ENUM('Confirmed','Cancelled') NOT NULL DEFAULT 'Confirmed',
    CONSTRAINT chk_price_paid CHECK (price_paid >= 0),
    CONSTRAINT fk_reg_participant FOREIGN KEY (participant_id) REFERENCES Participants(participant_id),
    CONSTRAINT fk_reg_ticket      FOREIGN KEY (ticket_type_id) REFERENCES Ticket_Types(ticket_type_id)
);

-- Money in (Payment) and money back (Refund) are separate rows
CREATE TABLE Payments (
    payment_id      INT AUTO_INCREMENT PRIMARY KEY,
    registration_id INT           NOT NULL,
    payment_type    ENUM('Payment','Refund') NOT NULL DEFAULT 'Payment',
    payment_method  ENUM('Credit Card','PayPal','Bank Transfer') NOT NULL,
    payment_date    DATE          NOT NULL,
    amount          DECIMAL(8, 2) NOT NULL,
    CONSTRAINT uq_payment     UNIQUE (registration_id, payment_type),
    CONSTRAINT chk_pay_amount CHECK (amount > 0),
    CONSTRAINT fk_pay_reg FOREIGN KEY (registration_id) REFERENCES Registrations(registration_id)
);

-- 1:1 with Registrations, the key is shared
CREATE TABLE Feedback (
    registration_id INT PRIMARY KEY,
    rating          INT NOT NULL,
    feedback_text   VARCHAR(300),
    CONSTRAINT chk_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT fk_fb_reg FOREIGN KEY (registration_id) REFERENCES Registrations(registration_id)
);

-- History of ticket price changes, written by a trigger
CREATE TABLE Ticket_Price_Log (
    log_id         INT AUTO_INCREMENT PRIMARY KEY,
    ticket_type_id INT           NOT NULL,
    old_price      DECIMAL(8, 2) NOT NULL,
    new_price      DECIMAL(8, 2) NOT NULL,
    changed_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_log_ticket FOREIGN KEY (ticket_type_id) REFERENCES Ticket_Types(ticket_type_id)
);

SHOW TABLES;
