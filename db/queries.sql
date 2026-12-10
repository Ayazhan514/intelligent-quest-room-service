-- QuestPro SQLite сұраныстары; әр сұраныс тиісті use case-ке арналған.
-- UC-01: Жарияланған квесттер каталогын көрсету.
SELECT id,title,difficulty,duration_minutes,min_players,max_players,price FROM quests WHERE status='published' ORDER BY title;
-- UC-02: Таңдалған күндегі бос уақыттар.
SELECT ts.id AS time_slot_id,q.title,r.name AS room_name,ts.start_time,ts.end_time FROM time_slots ts JOIN rooms r ON r.id=ts.room_id JOIN quests q ON q.id=r.quest_id WHERE ts.status='available' AND date(ts.start_time)=date('2026-12-11') ORDER BY ts.start_time;
-- UC-03: Клиенттің брондауларын толық ақпаратпен көрсету.
SELECT b.id,u.full_name,q.title,ts.start_time,b.player_count,b.total_price,b.status FROM bookings b JOIN users u ON u.id=b.user_id JOIN time_slots ts ON ts.id=b.time_slot_id JOIN rooms r ON r.id=ts.room_id JOIN quests q ON q.id=r.quest_id WHERE b.user_id=1 ORDER BY ts.start_time DESC;
-- UC-04: Әр квест бойынша брондау санын есептеу (JOIN + GROUP BY).
SELECT q.title,COUNT(b.id) AS booking_count FROM quests q JOIN rooms r ON r.quest_id=q.id LEFT JOIN time_slots ts ON ts.room_id=r.id LEFT JOIN bookings b ON b.time_slot_id=ts.id GROUP BY q.id,q.title ORDER BY booking_count DESC;
-- UC-05: Төленген төлемдердің жалпы сомасы.
SELECT COALESCE(SUM(amount),0) AS total_paid FROM payments WHERE payment_status='paid';
-- UC-06: Әр бөлмедегі жабдықтар тізімі.
SELECT r.name AS room_name,e.name AS equipment_name,re.quantity FROM room_equipment re JOIN rooms r ON r.id=re.room_id JOIN equipment e ON e.id=re.equipment_id ORDER BY r.name,e.name;
-- UC-07: Квесттер бойынша орташа рейтинг.
SELECT q.title,ROUND(AVG(rv.rating),2) AS average_rating,COUNT(rv.id) AS review_count FROM reviews rv JOIN bookings b ON b.id=rv.booking_id JOIN time_slots ts ON ts.id=b.time_slot_id JOIN rooms r ON r.id=ts.room_id JOIN quests q ON q.id=r.quest_id GROUP BY q.id,q.title ORDER BY average_rating DESC;
-- UC-08: Брондау мәртебелері бойынша статистика.
SELECT status,COUNT(*) AS booking_count FROM bookings GROUP BY status ORDER BY booking_count DESC;
