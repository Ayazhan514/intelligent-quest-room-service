
-- =====================================================
-- 03. SQL СҰРАНЫСТАРЫ
-- Жоба: Квест-бөлмелердің жұмысын автоматтандыруға
-- арналған интеллектуалды веб-сервис
-- =====================================================

USE quest_room_db;

-- 1. Барлық пайдаланушыларды шығару
SELECT
    user_id,
    full_name,
    email,
    phone,
    role
FROM users;

-- 2. Барлық квест-бөлмелер туралы ақпарат
SELECT
    room_id,
    name,
    difficulty_level,
    duration_minutes,
    max_players,
    base_price,
    location,
    status
FROM quest_rooms;

-- 3. Қолжетімді уақыт кестесін көрсету
SELECT
    s.schedule_id,
    q.name AS quest_name,
    s.start_at,
    s.end_at,
    u.full_name AS staff_name
FROM schedules s
JOIN quest_rooms q ON s.room_id = q.room_id
LEFT JOIN users u ON s.staff_id = u.user_id
WHERE s.status = 'available';

-- 4. Брондаулар туралы толық ақпарат
SELECT
    b.booking_id,
    u.full_name AS client_name,
    q.name AS quest_name,
    s.start_at,
    b.player_count,
    b.total_price,
    b.status
FROM bookings b
JOIN users u ON b.user_id = u.user_id
JOIN schedules s ON b.schedule_id = s.schedule_id
JOIN quest_rooms q ON s.room_id = q.room_id;

-- 5. Әр квест-бөлме бойынша брондау санын есептеу
SELECT
    q.name AS quest_name,
    COUNT(b.booking_id) AS booking_count
FROM quest_rooms q
LEFT JOIN schedules s ON q.room_id = s.room_id
LEFT JOIN bookings b ON s.schedule_id = b.schedule_id
GROUP BY q.room_id, q.name;

-- 6. Төлемдердің жалпы сомасын есептеу
SELECT
    SUM(amount) AS total_paid
FROM payments
WHERE status = 'paid';

-- 7. Әр пайдаланушының брондау санын анықтау
SELECT
    u.full_name,
    COUNT(b.booking_id) AS booking_count
FROM users u
LEFT JOIN bookings b ON u.user_id = b.user_id
GROUP BY u.user_id, u.full_name;

-- 8. Квест-бөлмелердің орташа бағасын анықтау
SELECT
    AVG(base_price) AS average_price
FROM quest_rooms;

-- 9. Пікірлер мен рейтингтерді көрсету
SELECT
    u.full_name AS client_name,
    q.name AS quest_name,
    r.rating,
    r.comment,
    r.created_at
FROM reviews r
JOIN bookings b ON r.booking_id = b.booking_id
JOIN users u ON b.user_id = u.user_id
JOIN schedules s ON b.schedule_id = s.schedule_id
JOIN quest_rooms q ON s.room_id = q.room_id;

-- 10. Брондау мәртебелері бойынша статистика
SELECT
    status,
    COUNT(*) AS booking_count
FROM bookings
GROUP BY status;
