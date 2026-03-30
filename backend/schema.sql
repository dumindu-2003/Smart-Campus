-- Create database and use it
CREATE DATABASE IF NOT EXISTS `smart-campus`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `smart-campus`;

-- USERS
CREATE TABLE users (
    id           BIGINT AUTO_INCREMENT PRIMARY KEY,
    username     VARCHAR(50)  NOT NULL UNIQUE,
    full_name    VARCHAR(100) NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role         ENUM('STUDENT','STAFF','TECHNICIAN','ADMIN') NOT NULL,
    is_active    TINYINT(1) NOT NULL DEFAULT 1,
    created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- RESOURCES (rooms, labs, equipment, etc.)
CREATE TABLE resources (
    id           BIGINT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    type         ENUM('ROOM','LAB','EQUIPMENT') NOT NULL,
    location     VARCHAR(150) NOT NULL,
    capacity     INT NULL,
    is_active    TINYINT(1) NOT NULL DEFAULT 1,
    created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- BOOKINGS (facility & asset bookings)
CREATE TABLE bookings (
    id             BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id        BIGINT NOT NULL,
    resource_id    BIGINT NOT NULL,
    start_time     DATETIME NOT NULL,
    end_time       DATETIME NOT NULL,
    status         ENUM('PENDING','APPROVED','REJECTED','CANCELLED','COMPLETED') NOT NULL DEFAULT 'PENDING',
    purpose        VARCHAR(255),
    created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_bookings_user
        FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT fk_bookings_resource
        FOREIGN KEY (resource_id) REFERENCES resources(id)
) ENGINE=InnoDB;

-- TICKETS (maintenance / incident)
CREATE TABLE tickets (
    id             BIGINT AUTO_INCREMENT PRIMARY KEY,
    created_by_id  BIGINT NOT NULL,
    assigned_to_id BIGINT NULL,
    resource_id    BIGINT NULL,
    title          VARCHAR(150) NOT NULL,
    description    TEXT NOT NULL,
    status         ENUM('OPEN','IN_PROGRESS','ON_HOLD','RESOLVED','CLOSED') NOT NULL DEFAULT 'OPEN',
    priority       ENUM('LOW','MEDIUM','HIGH','CRITICAL') NOT NULL DEFAULT 'MEDIUM',
    created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_tickets_created_by
        FOREIGN KEY (created_by_id) REFERENCES users(id),
    CONSTRAINT fk_tickets_assigned_to
        FOREIGN KEY (assigned_to_id) REFERENCES users(id),
    CONSTRAINT fk_tickets_resource
        FOREIGN KEY (resource_id) REFERENCES resources(id)
) ENGINE=InnoDB;

-- TICKET ATTACHMENTS
CREATE TABLE tickect_attachments (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    ticket_id   BIGINT NOT NULL,
    file_name   VARCHAR(255) NOT NULL,
    file_path   VARCHAR(500) NOT NULL,
    uploaded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_attachments_ticket
        FOREIGN KEY (ticket_id) REFERENCES tickets(id)
) ENGINE=InnoDB;

-- COMMENTS (on tickets)
CREATE TABLE comments (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    ticket_id   BIGINT NOT NULL,
    author_id   BIGINT NOT NULL,
    content     TEXT NOT NULL,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_comments_ticket
        FOREIGN KEY (ticket_id) REFERENCES tickets(id),
    CONSTRAINT fk_comments_author
        FOREIGN KEY (author_id) REFERENCES users(id)
) ENGINE=InnoDB;

-- NOTIFICATIONS (for users about bookings/tickets)
CREATE TABLE notifications (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id       BIGINT NOT NULL,
    type          ENUM('BOOKING','TICKET','SYSTEM') NOT NULL,
    related_id    BIGINT NULL,   -- could point to booking or ticket id (by convention)
    message       VARCHAR(255) NOT NULL,
    is_read       TINYINT(1) NOT NULL DEFAULT 0,
    created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notifications_user
        FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

-- SAMPLE DATA -----------------------------------------------------

-- Users
INSERT INTO users (username, full_name, email, password_hash, role)
VALUES
 ('admin1','Admin One','admin1@campus.edu','dummy-hash','ADMIN'),
 ('tech1','Tech One','tech1@campus.edu','dummy-hash','TECHNICIAN'),
 ('staff1','Staff One','staff1@campus.edu','dummy-hash','STAFF'),
 ('stud1','Student One','stud1@campus.edu','dummy-hash','STUDENT');

-- Resources
INSERT INTO resources (name, type, location, capacity)
VALUES
 ('Lecture Hall A','ROOM','Building A, Floor 1',120),
 ('Computer Lab B','LAB','Building B, Floor 2',40),
 ('Projector #1','EQUIPMENT','Equipment Store Room',NULL);

-- Bookings
INSERT INTO bookings (user_id, resource_id, start_time, end_time, status, purpose)
VALUES
 (4, 1, '2026-04-01 09:00:00', '2026-04-01 11:00:00', 'APPROVED', 'Guest lecture'),
 (3, 2, '2026-04-02 14:00:00', '2026-04-02 16:00:00', 'PENDING', 'Lab session');

-- Tickets
INSERT INTO tickets (created_by_id, assigned_to_id, resource_id, title, description, status, priority)
VALUES
 (4, 2, 2, 'Broken PC in Lab B', 'One workstation does not boot.', 'IN_PROGRESS', 'HIGH'),
 (3, NULL, 1, 'Projector flickering', 'Projector in Lecture Hall A flickers randomly.', 'OPEN', 'MEDIUM');

-- Attachments
INSERT INTO tickect_attachments (ticket_id, file_name, file_path)
VALUES
 (1, 'pc_error.jpg', '/attachments/tickets/1/pc_error.jpg');

-- Comments
INSERT INTO comments (ticket_id, author_id, content)
VALUES
 (1, 2, 'Investigating the issue, seems like PSU failure.'),
 (1, 4, 'Please fix before Friday''s lab.');

-- Notifications
INSERT INTO notifications (user_id, type, related_id, message)
VALUES
 (4, 'BOOKING', 1, 'Your booking for Lecture Hall A has been approved.'),
 (2, 'TICKET', 1, 'New ticket assigned: Broken PC in Lab B.');