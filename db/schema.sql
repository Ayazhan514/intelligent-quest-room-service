-- QuestPro SQLite 3 schema: canonical 10-entity ER model.
PRAGMA foreign_keys = ON;
BEGIN TRANSACTION;
CREATE TABLE roles(id INTEGER PRIMARY KEY AUTOINCREMENT,name TEXT NOT NULL UNIQUE CHECK(length(name) BETWEEN 2 AND 50),description TEXT);
CREATE TABLE users(id INTEGER PRIMARY KEY AUTOINCREMENT,role_id INTEGER NOT NULL,full_name TEXT NOT NULL CHECK(length(trim(full_name))>=2),email TEXT NOT NULL UNIQUE COLLATE NOCASE,password_hash TEXT NOT NULL,phone TEXT,created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,FOREIGN KEY(role_id) REFERENCES roles(id) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE quests(id INTEGER PRIMARY KEY AUTOINCREMENT,title TEXT NOT NULL,description TEXT NOT NULL,difficulty TEXT NOT NULL CHECK(difficulty IN('easy','medium','hard')),duration_minutes INTEGER NOT NULL CHECK(duration_minutes>0),min_players INTEGER NOT NULL CHECK(min_players>0),max_players INTEGER NOT NULL CHECK(max_players>=min_players),price NUMERIC NOT NULL CHECK(price>=0),status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN('draft','published','archived')));
CREATE TABLE rooms(id INTEGER PRIMARY KEY AUTOINCREMENT,quest_id INTEGER NOT NULL,name TEXT NOT NULL,capacity INTEGER NOT NULL CHECK(capacity>0),status TEXT NOT NULL DEFAULT 'active' CHECK(status IN('active','maintenance','inactive')),FOREIGN KEY(quest_id) REFERENCES quests(id) ON UPDATE CASCADE ON DELETE RESTRICT,UNIQUE(quest_id,name));
CREATE TABLE time_slots(id INTEGER PRIMARY KEY AUTOINCREMENT,room_id INTEGER NOT NULL,start_time TEXT NOT NULL,end_time TEXT NOT NULL,status TEXT NOT NULL DEFAULT 'available' CHECK(status IN('available','blocked','booked')),FOREIGN KEY(room_id) REFERENCES rooms(id) ON UPDATE CASCADE ON DELETE RESTRICT,CHECK(datetime(end_time)>datetime(start_time)),UNIQUE(room_id,start_time));
CREATE TABLE bookings(id INTEGER PRIMARY KEY AUTOINCREMENT,user_id INTEGER NOT NULL,time_slot_id INTEGER NOT NULL,player_count INTEGER NOT NULL CHECK(player_count>0),total_price NUMERIC NOT NULL CHECK(total_price>=0),status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN('pending','confirmed','cancelled','completed')),created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,FOREIGN KEY(user_id) REFERENCES users(id) ON UPDATE CASCADE ON DELETE RESTRICT,FOREIGN KEY(time_slot_id) REFERENCES time_slots(id) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE payments(id INTEGER PRIMARY KEY AUTOINCREMENT,booking_id INTEGER NOT NULL,amount NUMERIC NOT NULL CHECK(amount>=0),payment_method TEXT NOT NULL CHECK(payment_method IN('cash','card','online')),payment_status TEXT NOT NULL DEFAULT 'pending' CHECK(payment_status IN('pending','paid','failed','refunded')),paid_at TEXT,FOREIGN KEY(booking_id) REFERENCES bookings(id) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE reviews(id INTEGER PRIMARY KEY AUTOINCREMENT,booking_id INTEGER NOT NULL UNIQUE,rating INTEGER NOT NULL CHECK(rating BETWEEN 1 AND 5),comment TEXT,created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,FOREIGN KEY(booking_id) REFERENCES bookings(id) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE equipment(id INTEGER PRIMARY KEY AUTOINCREMENT,name TEXT NOT NULL UNIQUE,description TEXT);
CREATE TABLE room_equipment(room_id INTEGER NOT NULL,equipment_id INTEGER NOT NULL,quantity INTEGER NOT NULL DEFAULT 1 CHECK(quantity>0),PRIMARY KEY(room_id,equipment_id),FOREIGN KEY(room_id) REFERENCES rooms(id) ON UPDATE CASCADE ON DELETE CASCADE,FOREIGN KEY(equipment_id) REFERENCES equipment(id) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE INDEX idx_users_role ON users(role_id);
CREATE INDEX idx_rooms_quest ON rooms(quest_id);
CREATE INDEX idx_slots_room_start ON time_slots(room_id,start_time);
CREATE INDEX idx_bookings_user ON bookings(user_id);
CREATE INDEX idx_bookings_slot_status ON bookings(time_slot_id,status);
CREATE INDEX idx_payments_booking ON payments(booking_id);

-- Test data: at least five rows for every entity.
INSERT INTO roles(name,description) VALUES
('client','Квестке тапсырыс беретін клиент'),('admin','Жүйе әкімшісі'),('operator','Брондауларды өңдейтін оператор'),('manager','Квест мазмұнын басқаратын менеджер'),('support','Клиенттерге қолдау көрсететін қызметкер');
INSERT INTO users(role_id,full_name,email,password_hash,phone) VALUES
(1,'Әлихан Нұрлан','alihan@example.test','demo_hash_1','+77010000001'),(1,'Айдана Серік','aidana@example.test','demo_hash_2','+77010000002'),(2,'Мирас Ермек','miras@example.test','demo_hash_3','+77010000003'),(3,'Аружан Қанат','aruzhan@example.test','demo_hash_4','+77010000004'),(4,'Данияр Асқар','daniyar@example.test','demo_hash_5','+77010000005');
INSERT INTO quests(title,description,difficulty,duration_minutes,min_players,max_players,price,status) VALUES
('Қашып құтылу','Уақыт шектеуінде жұмбақтарды шешу','medium',60,2,6,10000,'published'),('Қараңғы үй','Мистикалық атмосферадағы командалық ойын','hard',75,2,5,12000,'published'),('Жасырын код','Логикалық тапсырмалар тізбегі','easy',60,1,6,10000,'published'),('Уақыт машинасы','Уақыт желісін қалпына келтіру','medium',90,2,6,15000,'published'),('Фараон мазары','Ежелгі құпияларды ашу','hard',70,2,4,11000,'draft');
INSERT INTO rooms(quest_id,name,capacity,status) VALUES
(1,'Escape Hall A',6,'active'),(2,'Dark House B',5,'active'),(3,'Code Lab C',6,'active'),(4,'Time Chamber D',6,'active'),(5,'Pharaoh Room E',4,'maintenance');
INSERT INTO time_slots(room_id,start_time,end_time,status) VALUES
(1,'2026-12-11 10:00:00','2026-12-11 11:00:00','booked'),(2,'2026-12-11 12:00:00','2026-12-11 13:15:00','booked'),(3,'2026-12-11 14:00:00','2026-12-11 15:00:00','booked'),(4,'2026-12-12 10:00:00','2026-12-12 11:30:00','booked'),(5,'2026-12-12 13:00:00','2026-12-12 14:10:00','blocked');
INSERT INTO bookings(user_id,time_slot_id,player_count,total_price,status) VALUES
(1,1,4,10000,'confirmed'),(2,2,3,12000,'pending'),(1,3,2,10000,'completed'),(4,4,5,15000,'confirmed'),(2,5,2,11000,'cancelled');
INSERT INTO payments(booking_id,amount,payment_method,payment_status,paid_at) VALUES
(1,10000,'online','paid','2026-12-10 09:10:00'),(2,12000,'card','pending',NULL),(3,10000,'cash','paid','2026-12-09 12:00:00'),(4,15000,'online','paid','2026-12-10 10:00:00'),(5,11000,'card','refunded','2026-12-08 16:30:00');
INSERT INTO reviews(booking_id,rating,comment) VALUES
(1,5,'Өте қызықты квест!'),(2,4,'Жақсы ұйымдастырылған.'),(3,5,'Тапсырмалар ұнады.'),(4,4,'Командамен ойнауға ыңғайлы.'),(5,3,'Кейбір тапсырмалар күрделі болды.');
INSERT INTO equipment(name,description) VALUES
('Рация','Команда байланысына арналған құрылғы'),('Ультракүлгін шам','Жасырын белгілерді анықтау'),('Құлып жинағы','Интерактивті механикалық құлыптар'),('Дыбыс жүйесі','Ойын атмосферасына арналған'),('Қауіпсіздік камерасы','Операторлық бақылау');
INSERT INTO room_equipment(room_id,equipment_id,quantity) VALUES(1,1,2),(1,3,3),(2,2,1),(3,3,2),(4,4,1);
COMMIT;
