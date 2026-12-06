
-- =====================================================
-- Жоба: Квест-бөлмелердің жұмысын автоматтандыруға
-- арналған интеллектуалды веб-сервис
-- Деректер қоры: quest_room_db
-- ДҚБЖ: MySQL / MariaDB
-- =====================================================

CREATE DATABASE IF NOT EXISTS quest_room_db
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE quest_room_db;

-- 1. ПАЙДАЛАНУШЫЛАР
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('client', 'admin', 'staff') NOT NULL DEFAULT 'client',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. КВЕСТ-БӨЛМЕЛЕР
CREATE TABLE quest_rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    difficulty_level ENUM('easy', 'medium', 'hard') NOT NULL,
    duration_minutes INT NOT NULL,
    max_players INT NOT NULL,
    base_price DECIMAL(10,2) NOT NULL,
    location VARCHAR(255),
    status ENUM('active', 'maintenance', 'inactive')
        NOT NULL DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 3. УАҚЫТ КЕСТЕСІ
CREATE TABLE schedules (
    schedule_id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    staff_id INT NULL,
    start_at DATETIME NOT NULL,
    end_at DATETIME NOT NULL,
    status ENUM('available', 'blocked')
        NOT NULL DEFAULT 'available',

    CONSTRAINT fk_schedules_room
        FOREIGN KEY (room_id)
        REFERENCES quest_rooms(room_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_schedules_staff
        FOREIGN KEY (staff_id)
        REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,

    CONSTRAINT chk_schedule_time
        CHECK (end_at > start_at),

    INDEX idx_schedule_room_time (room_id, start_at)
) ENGINE=InnoDB;

-- 4. БРОНДАУЛАР
CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    schedule_id INT NOT NULL,
    player_count INT NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    status ENUM('pending', 'confirmed', 'cancelled', 'completed')
        NOT NULL DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cancelled_at DATETIME NULL,

    CONSTRAINT fk_bookings_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_bookings_schedule
        FOREIGN KEY (schedule_id)
        REFERENCES schedules(schedule_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT chk_booking_players
        CHECK (player_count > 0),

    INDEX idx_bookings_user (user_id),
    INDEX idx_bookings_schedule_status (schedule_id, status)
) ENGINE=InnoDB;

-- 5. ТӨЛЕМДЕР
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method ENUM('cash', 'card', 'online') NOT NULL,
    transaction_reference VARCHAR(150) UNIQUE,
    status ENUM('pending', 'paid', 'failed', 'refunded')
        NOT NULL DEFAULT 'pending',
    paid_at DATETIME NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_payments_booking
        FOREIGN KEY (booking_id)
        REFERENCES bookings(booking_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    INDEX idx_payments_booking (booking_id)
) ENGINE=InnoDB;

-- 6. ПІКІРЛЕР
CREATE TABLE reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL UNIQUE,
    rating TINYINT NOT NULL,
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_reviews_booking
        FOREIGN KEY (booking_id)
        REFERENCES bookings(booking_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT chk_review_rating
        CHECK (rating BETWEEN 1 AND 5)
) ENGINE=InnoDB;

-- 7. ХАБАРЛАНДЫРУЛАР
CREATE TABLE notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    booking_id INT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    notification_type VARCHAR(50),
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_notifications_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_notifications_booking
        FOREIGN KEY (booking_id)
        REFERENCES bookings(booking_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,

    INDEX idx_notifications_user (user_id)
) ENGINE=InnoDB;

-- 8. ҰСЫНЫМДАР
CREATE TABLE recommendations (
    recommendation_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    room_id INT NOT NULL,
    reason TEXT,
    score DECIMAL(5,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_shown BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT fk_recommendations_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_recommendations_room
        FOREIGN KEY (room_id)
        REFERENCES quest_rooms(room_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    INDEX idx_recommendations_user (user_id)
) ENGINE=InnoDB;

-- 9. БРОНДАУ ТАРИХЫ
CREATE TABLE booking_history (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    changed_by_user_id INT NULL,
    old_status VARCHAR(30),
    new_status VARCHAR(30) NOT NULL,
    comment TEXT,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_history_booking
        FOREIGN KEY (booking_id)
        REFERENCES bookings(booking_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_history_user
        FOREIGN KEY (changed_by_user_id)
        REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,

    INDEX idx_history_booking (booking_id)
) ENGINE=InnoDB;

-- КЕСТЕЛЕРДІҢ ҚҰРЫЛУЫН ТЕКСЕРУ
SHOW TABLES;
