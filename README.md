# QuestPro — квест-бөлмелердің жұмысын автоматтандыруға арналған интеллектуалды веб-сервис

**Дипломдық жоба тақырыбы:** «Квест-бөлмелердің жұмысын автоматтандыруға арналған интеллектуалды веб-сервисті әзірлеу».

## Жоба мақсаты
QuestPro квест-бөлмелердің жұмыс үдерістерін бір веб-сервиске біріктіреді. Клиент квест каталогын қарайды, бос уақытты таңдайды, брондау мен төлем жасайды және пікір қалдырады. Әкімші/оператор квесттерді, бөлмелерді, жабдықты, кестені және брондауларды басқарады.

## Рөлдер
- **Клиент:** квестті таңдау, уақыт слоттарын көру, брондау, төлем және пікір.
- **Әкімші:** пайдаланушылар мен рөлдерді, квесттерді, бөлмелерді, жабдықты және есептерді басқару.
- **Оператор:** брондауларды тексеру, растау/болдырмау және кестені бақылау.

## Архитектура және технологиялар
- Web UI: HTML5, CSS3, JavaScript.
- Серверлік қабат: PHP 8.x, Apache (XAMPP), PDO prepared statements.
- Деректер қоры: **SQLite 3** (db/schema.sql).
- Сыртқы интеграциялар: төлем шлюзі және Email/SMS сервисі — архитектуралық интеграция нүктелері; нақты провайдер конфигурациясы бөлек орындалады.
- Қауіпсіздік: password hashing, серверлік RBAC, CSRF қорғанысы, input validation, HTTPS.

## Репозиторий құрылымы
```text
.
├── README.md
├── prototype.txt
├── diagrams/
│   ├── 01-usecase.drawio / 01-usecase.png
│   ├── 02-class.drawio / 02-class.png
│   ├── 03-activity.drawio / 03-activity.png
│   ├── 04-sequence.drawio / 04-sequence.png
│   ├── 05-er.drawio
│   ├── 05-c4-context.drawio
│   ├── 05-c4-container.drawio
│   └── ui/ (Figma PNG экспорттары)
├── db/schema.sql
├── db/queries.sql
├── code/RecommendationStrategy.php
└── docs/tests.md, docs/quality.md
```

## 1–4-жұмыстар: UML диаграммалары
### Use Case
![Use Case](diagrams/01-usecase.png)
### Class Diagram
![Class](diagrams/02-class.png)
### Activity Diagram
![Activity](diagrams/03-activity.png)
### Sequence Diagram
![Sequence](diagrams/04-sequence.png)

## 5-жұмыс: деректер қоры және C4 архитектурасы

### ER диаграммасы
Төмендегі ER диаграммасы GitHub README ішінде тікелей көрсетіледі. Диаграмманың өңделетін нұсқасы: [05-er.drawio](diagrams/05-er.drawio).

```mermaid
erDiagram
    ROLES ||--o{ USERS : "бір рөлде көп пайдаланушы"
    QUESTS ||--o{ ROOMS : "квестке тиесілі бөлмелер"
    ROOMS ||--o{ TIME_SLOTS : "бөлменің уақыт слоттары"
    USERS ||--o{ BOOKINGS : "пайдаланушы брондайды"
    TIME_SLOTS ||--o{ BOOKINGS : "слотқа брондаулар"
    BOOKINGS ||--o{ PAYMENTS : "төлем әрекеттері"
    BOOKINGS ||--o| REVIEWS : "бір брондауға 0 не 1 пікір"
    ROOMS ||--o{ ROOM_EQUIPMENT : "бөлме жабдығы"
    EQUIPMENT ||--o{ ROOM_EQUIPMENT : "жабдықтың бөлмелерге тіркелуі"

    ROLES {
        INTEGER id PK
        TEXT name UK
        TEXT description
    }
    USERS {
        INTEGER id PK
        INTEGER role_id FK
        TEXT full_name
        TEXT email UK
        TEXT password_hash
        TEXT phone
        TEXT created_at
    }
    QUESTS {
        INTEGER id PK
        TEXT title
        TEXT description
        TEXT difficulty
        INTEGER duration_minutes
        INTEGER min_players
        INTEGER max_players
        NUMERIC price
        TEXT status
    }
    ROOMS {
        INTEGER id PK
        INTEGER quest_id FK
        TEXT name
        INTEGER capacity
        TEXT status
    }
    TIME_SLOTS {
        INTEGER id PK
        INTEGER room_id FK
        TEXT start_time
        TEXT end_time
        TEXT status
    }
    BOOKINGS {
        INTEGER id PK
        INTEGER user_id FK
        INTEGER time_slot_id FK
        INTEGER player_count
        NUMERIC total_price
        TEXT status
        TEXT created_at
    }
    PAYMENTS {
        INTEGER id PK
        INTEGER booking_id FK
        NUMERIC amount
        TEXT payment_method
        TEXT payment_status
        TEXT paid_at
    }
    REVIEWS {
        INTEGER id PK
        INTEGER booking_id FK, UK
        INTEGER rating
        TEXT comment
        TEXT created_at
    }
    EQUIPMENT {
        INTEGER id PK
        TEXT name UK
        TEXT description
    }
    ROOM_EQUIPMENT {
        INTEGER room_id PK, FK
        INTEGER equipment_id PK, FK
        INTEGER quantity
    }
```

ER моделі SQLite 3 схемасымен бірдей 10 кестеден тұрады: roles, users, quests, rooms, time_slots, bookings, payments, reviews, equipment, room_equipment. PK — бастапқы кілт, FK — сыртқы кілт, UK — UNIQUE шектеуі. ROOMS пен EQUIPMENT арасындағы M:N байланысы ROOM_EQUIPMENT аралық кестесі арқылы іске асады.

SQL схемасы: [db/schema.sql](db/schema.sql), сұраныстар: [db/queries.sql](db/queries.sql).

### C4 Context

Төмендегі C4 Context диаграммасы GitHub README ішінде тікелей көрсетіледі. Өңделетін нұсқа: [05-c4-context.drawio](diagrams/05-c4-context.drawio).

```mermaid
flowchart LR
    client["Клиент<br/>Квест таңдау, бос уақытты көру,<br/>брондау, төлем, пікір"]
    admin["Әкімші / Оператор<br/>Квесттерді, бөлмелерді,<br/>кесте мен брондауды басқару"]
    system["QuestPro<br/>Квест-бөлмелерді басқаруға<br/>арналған веб-сервис"]
    payment["Сыртқы төлем шлюзі<br/>Төлемді растау және callback"]
    notify["Email / SMS сервисі<br/>Растау және еске салу"]

    client -->|"HTTPS · каталог, брондау, төлем"| system
    admin -->|"HTTPS · басқару сұраныстары"| system
    system -->|"HTTPS API · төлем сұрауы / callback"| payment
    system -->|"HTTPS API · хабарлама жіберу"| notify
```

### C4 Container

Төмендегі C4 Container диаграммасы GitHub README ішінде тікелей көрсетіледі. Өңделетін нұсқа: [05-c4-container.drawio](diagrams/05-c4-container.drawio).

```mermaid
flowchart LR
    browser["Web Browser<br/>HTML5 · CSS3 · JavaScript<br/>Client + Admin UI"]

    subgraph questpro["QUESTPRO SYSTEM"]
        app["PHP Web Application<br/>PHP 8.x · Apache (XAMPP)<br/>Authentication · RBAC<br/>Quest / Room Management<br/>Availability · Booking · Payment orchestration<br/>Reviews · Reporting · Recommendation Strategy"]
        db[("SQLite 3 Database<br/>roles · users · quests · rooms · time_slots<br/>bookings · payments · reviews<br/>equipment · room_equipment<br/>PK / FK / UNIQUE / CHECK")]
    end

    pay["Payment Provider<br/>External HTTPS API"]
    mail["Email / SMS Provider<br/>External HTTPS API"]

    browser -->|"HTTPS · form / JSON"| app
    app -->|"PDO · SQL"| db
    app -->|"HTTPS API · payment request / callback"| pay
    app -->|"HTTPS API · notification"| mail
```

Контейнердегі ДҚБЖ — SQLite 3; кестелер тізімі db/schema.sql схемасымен сәйкес келеді.

### SQLite іске қосу
Python орнатылған ортада:
```bash
python -c "import sqlite3; c=sqlite3.connect('questpro.db'); c.executescript(open('db/schema.sql', encoding='utf-8').read()); print(c.execute(\"SELECT name FROM sqlite_master WHERE type='table' ORDER BY name\").fetchall()); c.close()"
```
SQLite CLI арқылы сұраныстарды орындау:
```bash
sqlite3 questpro.db < db/queries.sql
```
schema.sql тест деректерін де қосады; оны бос деректер қорында бір рет орындаңыз.

## 6-жұмыс: интерфейс және Figma
**Figma:** [QuestPro — Әкімші және клиент интерфейстері](https://www.figma.com/design/BeKs92s8G6UTYzfCUyAMU7/QuestPro-%E2%80%94-%D3%98%D0%BA%D1%96%D0%BC%D1%88%D1%96-%D0%B6%D3%99%D0%BD%D0%B5-%D0%BA%D0%BB%D0%B8%D0%B5%D0%BD%D1%82-%D0%B8%D0%BD%D1%82%D0%B5%D1%80%D1%84%D0%B5%D0%B9%D1%81%D1%82%D0%B5%D1%80%D1%96?node-id=0-1&p=f&t=9zNFGUreanmszYvp-0)

Figma ішінде Anyone with the link can view рұқсатын тексеріңіз. Экран PNG экспорттары diagrams/ui/ ішіне орналастырылуы тиіс; бұл экспорттар репозиторийге әлі қосылған жоқ.

## Жобалау үлгісі және SOLID
Квест ұсынымдарын есептеу үшін Strategy үлгісі таңдалды. RecommendationStrategy интерфейсін BudgetStrategy және DifficultyStrategy іске асырады; RecommendationService алгоритмді ауыстыра алады. Бұл Open/Closed және Dependency Inversion қағидаларын қолдайды. Код: [code/RecommendationStrategy.php](code/RecommendationStrategy.php).

## Тестілеу және сапа
- [Тест-кейстер](docs/tests.md) — 15 тест, оның ішінде теріс сценарийлер.
- [Сапа және қауіпсіздік](docs/quality.md) — STRIDE қауіптері, қорғаныс шаралары және өлшенетін өнімділік талаптары.

## Диаграммаларды өңдеу
.drawio файлдарын [diagrams.net](https://app.diagrams.net/) арқылы ашуға болады. PNG нұсқаларын экспорттап, diagrams/ ішіндегі тиісті файлдарды жаңартыңыз.

## Жоба мәртебесі
Бұл репозиторий жобалау артефактілерін, деректер моделін, SQL сұраныстарын, қауіпсіздік және тестілеу құжаттамасын қамтиды. Нақты төлем провайдері, Email/SMS интеграциясы және production deploy конфигурациясы іске қосылған деп есептелмейді; оларды іске асыру бөлек орындалады.
