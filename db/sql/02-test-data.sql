
USE quest_room_db;

-- 1. ПАЙДАЛАНУШЫЛАР
INSERT INTO users
(full_name, email, phone, password_hash, role)
VALUES
('Әлихан Нұрлан', 'alihan@example.com', '+77010000001', 'test_hash_client', 'client'),
('Айдана Серік', 'aidana@example.com', '+77010000002', 'test_hash_admin', 'admin'),
('Мирас Ермек', 'miras@example.com', '+77010000003', 'test_hash_staff', 'staff');

-- 2. КВЕСТ-БӨЛМЕЛЕР
INSERT INTO quest_rooms
(name, description, difficulty_level, duration_minutes,
 max_players, base_price, location, status)
VALUES
('Құпия бөлме', 'Жұмбақтарды шешуге арналған квест', 'medium',
 60, 6, 12000.00, 'Алматы қаласы', 'active'),

('Қараңғы лабиринт', 'Қорқынышты атмосферадағы квест', 'hard',
 90, 8, 18000.00, 'Алматы қаласы', 'active');

-- 3. УАҚЫТ КЕСТЕСІ
INSERT INTO schedules
(room_id, staff_id, start_at, end_at, status)
VALUES
(1, 3, '2026-12-10 14:00:00', '2026-12-10 15:00:00', 'available'),
(2, 3, '2026-12-10 16:00:00', '2026-12-10 17:30:00', 'available');

-- 4. БРОНДАУЛАР
INSERT INTO bookings
(user_id, schedule_id, player_count, total_price, status)
VALUES
(1, 1, 4, 12000.00, 'confirmed'),
(1, 2, 5, 18000.00, 'pending');

-- 5. ТӨЛЕМДЕР
INSERT INTO payments
(booking_id, amount, payment_method, transaction_reference, status, paid_at)
VALUES
(1, 12000.00, 'online', 'TEST-TRANSACTION-001', 'paid',
 '2026-12-06 12:00:00'),
(2, 18000.00, 'card', 'TEST-TRANSACTION-002', 'pending', NULL);

-- 6. ПІКІРЛЕР
INSERT INTO reviews
(booking_id, rating, comment)
VALUES
(1, 5, 'Квест өте қызықты болды!');

-- 7. ХАБАРЛАНДЫРУЛАР
INSERT INTO notifications
(user_id, booking_id, title, message, notification_type, is_read)
VALUES
(1, 1, 'Брондау расталды',
 'Сіздің квест-бөлмеге брондауыңыз расталды.',
 'booking', FALSE);

-- 8. ҰСЫНЫМДАР
INSERT INTO recommendations
(user_id, room_id, reason, score, is_shown)
VALUES
(1, 2, 'Пайдаланушыға күрделі квесттер ұсынылды.',
 95.50, TRUE);

-- 9. БРОНДАУ ТАРИХЫ
INSERT INTO booking_history
(booking_id, changed_by_user_id, old_status, new_status, comment)
VALUES
(1, 2, 'pending', 'confirmed',
 'Әкімші брондауды растады');

-- ТЕСТІЛІК ДЕРЕКТЕРДІ ТЕКСЕРУ
SELECT * FROM users;
SELECT * FROM quest_rooms;
SELECT * FROM bookings;
