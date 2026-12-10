# QuestPro — квест-бөлмелердің жұмысын автоматтандыруға арналған интеллектуалды веб-сервис

**Дипломдық жоба тақырыбы:** «Квест-бөлмелердің жұмысын автоматтандыру үшін интеллектуалды веб-сервисті әзірлеу».

QuestPro клиентке квестті таңдау, бос уақытты қарау, брондау және төлем мәртебесін бақылау мүмкіндігін, ал әкімші/операторға квесттерді, бөлмелерді, жабдықты, кестені және брондауларды басқару мүмкіндігін ұсынатын жобалық веб-сервис.

> **Жоба мәртебесі:** репозиторийде UML/C4 диаграммаларының өңделетін Draw.io көздері, SQLite схемасы, SQL сұраныстары, Strategy үлгісінің PHP мысалы, тест-кейстер және сапа/қауіпсіздік талаптары бар. Төлем және Email/SMS — архитектуралық интеграция нүктелері; production интеграциялары іске қосылды деп есептелмейді.

## Мақсат және рөлдер
- **Клиент:** тіркелу/кіру, каталогты қарау, сүзу, бос слотты таңдау, брондау, төлем, пікір.
- **Әкімші:** пайдаланушылар мен рөлдерді, квесттерді, бөлмелерді, жабдықты және есептерді басқару.
- **Оператор:** брондауларды тексеру, растау/болдырмау, кестені бақылау.

## Технологиялар
| Қабат | Технология |
|---|---|
| Интерфейс | HTML5, CSS3, JavaScript |
| Сервер | PHP 8.x, Apache (XAMPP), PDO |
| ДҚБЖ | SQLite 3 |
| Диаграммалар | diagrams.net / Draw.io |
| Прототип | Figma |
| Қауіпсіздік | Password hashing, RBAC, CSRF, input validation, HTTPS |

**Бірыңғай дереккөз:** негізгі деректер қоры — `db/schema.sql`. ER және C4 Container диаграммалары осы SQLite 3 моделіне сәйкестендірілген. Ескі MySQL/MariaDB нұсқалары белсенді репозиторий құрылымынан алынып тасталды.

## Репозиторий құрылымы
```text
.
├── README.md
├── prototype.txt
├── diagrams/
│   ├── 01-usecase.drawio / 01-usecase.png
│   ├── 02-class.drawio / 02-class.png / 02-class-strategy.svg
│   ├── 03-activity.drawio / 03-activity.png
│   ├── 04-sequence.drawio / 04-sequence.png
│   ├── 05-er.drawio / 05-er.png / 05-er.svg
│   ├── 05-c4-context.drawio / 05-c4-context.png / 05-c4-context.svg
│   ├── 05-c4-container.drawio / 05-c4-container.png / 05-c4-container.svg
│   └── ui/ (Figma экспорттары дайын болғанда қосылады)
├── db/ (schema.sql, queries.sql)
├── code/ (RecommendationStrategy.php)
└── docs/ (tests.md, quality.md)
```

## 1–4-жұмыстар: UML
### Use Case
![Use Case](diagrams/01-usecase.png)  
Өңделетін нұсқа: [01-usecase.drawio](diagrams/01-usecase.drawio).

### Class
![Class + Strategy](diagrams/02-class-strategy.svg)  
Өңделетін нұсқа: [02-class.drawio](diagrams/02-class.drawio). Strategy үлгісі үшін `RecommendationStrategy`, `BudgetStrategy`, `DifficultyStrategy`, `RecommendationService` элементтері қосылған. Ескі PNG файлы әлі қайта экспортталуы керек.

### Activity
![Activity](diagrams/03-activity.png)  
Өңделетін нұсқа: [03-activity.drawio](diagrams/03-activity.drawio).

### Sequence
![Sequence](diagrams/04-sequence.png)  
Өңделетін нұсқа: [04-sequence.drawio](diagrams/04-sequence.drawio).

## 5-жұмыс: деректер қоры және C4
### ER диаграммасы
![ER diagram](diagrams/05-er.svg)  
Өңделетін нұсқа: [05-er.drawio](diagrams/05-er.drawio).

ER моделі SQLite схемасымен бірдей **10 кестеден** тұрады: `roles`, `users`, `quests`, `rooms`, `time_slots`, `bookings`, `payments`, `reviews`, `equipment`, `room_equipment`. Негізгі байланыстар: `roles 1:N users`, `quests 1:N rooms`, `rooms 1:N time_slots`, `users 1:N bookings`, `time_slots 1:N bookings`, `bookings 1:N payments`, `bookings 1:0..1 reviews`; `rooms` пен `equipment` арасындағы M:N байланысы `room_equipment` арқылы шешіледі.

### SQL файлдары
- [db/schema.sql](db/schema.sql) — 10 кесте, PK/FK, NOT NULL, UNIQUE, CHECK, индекстер және тест деректері.
- [db/queries.sql](db/queries.sql) — негізгі сценарийлерге арналған SQL сұраныстары, JOIN және GROUP BY.

### C4 Context
![C4 Context](diagrams/05-c4-context.svg)  
Өңделетін нұсқа: [05-c4-context.drawio](diagrams/05-c4-context.drawio).

### C4 Container
![C4 Container](diagrams/05-c4-container.svg)  
Өңделетін нұсқа: [05-c4-container.drawio](diagrams/05-c4-container.drawio). Контейнерлер: Web Browser (HTML/CSS/JavaScript), PHP Web Application (PHP 8.x/Apache), SQLite 3 Database. Байланыстар: HTTPS/form/JSON, PDO/SQL және сыртқы HTTPS API.

### ДҚ іске қосу
```bash
python -c "import sqlite3; c=sqlite3.connect('questpro.db'); c.executescript(open('db/schema.sql', encoding='utf-8').read()); print(c.execute(\"SELECT name FROM sqlite_master WHERE type='table' ORDER BY name\").fetchall()); c.close()"
```
10 кесте шығуы керек. `schema.sql` тест деректерін де енгізеді, сондықтан бос деректер қорында бір рет орындаңыз. Сұраныстар: `sqlite3 questpro.db < db/queries.sql`.

## 6-жұмыс: интерфейс, Strategy және сапа
### Figma прототипі
**Figma файлы:** [QuestPro](https://www.figma.com/design/BeKs92s8G6UTYzfCUyAMU7/QuestPro).

8 экран: 1) Кіру; 2) Квест каталогы; 3) Квест мәліметі; 4) Күн/уақыт таңдау; 5) Брондау деректері; 6) Төлем; 7) Растау; 8) Жеке кабинет/брондаулар. PNG экспорттары әзірге репозиторийге енгізілген жоқ. Рұқсат берілген соң 8 экран экспортталып, `diagrams/ui/` ішіне `01-login.png` … `08-my-bookings.png` атауларымен қосылады. Файл сілтемесі [prototype.txt](prototype.txt) ішінде берілген.

### Strategy үлгісі
[code/RecommendationStrategy.php](code/RecommendationStrategy.php) файлында `RecommendationStrategy` интерфейсі, `BudgetStrategy`, `DifficultyStrategy` және `RecommendationService` бар. Сервис таңдалған стратегияға ұсыныстарды есептеуді делегаттайды. Бұл Open/Closed Principle және Dependency Inversion Principle қағидаларын көрсетеді. Диаграмма: [02-class.drawio](diagrams/02-class.drawio).

### Тест және сапа
[docs/tests.md](docs/tests.md) — тіркелу, кіру, каталог, сүзгі, слот, брондау, төлем, пікір және әкімші рұқсаттарына арналған тест-кейстер. [docs/quality.md](docs/quality.md) — STRIDE қауіптері, қорғаныс шаралары және өнімділік талаптары.

## Жергілікті тексеру
1. Репозиторийді клондаңыз.
2. Python 3 немесе SQLite 3 орнатыңыз.
3. Бос деректер қорында `db/schema.sql` орындап, 10 кестені тексеріңіз.
4. `db/queries.sql` сұраныстарын орындаңыз.
5. Draw.io көздері мен визуалды экспорттарды салыстырыңыз.
6. Figma-дағы 8 экран мен негізгі сценарий өтулерін тексеріңіз.
7. `docs/tests.md` және `docs/quality.md` файлдарын қарап шығыңыз.

## Шектеулер
- Төлем шлюзі мен Email/SMS — архитектуралық интеграция нүктелері; production кілттері мен callback өңдеу конфигурацияланбаған.
- `RecommendationStrategy.php` — Strategy үлгісінің жұмыс істейтін PHP мысалы; толық веб-қосымшаға интеграция бөлек іске асыруды қажет етеді.
- Диаграммалардың PNG экспорты Draw.io көздері өзгерген сайын қайта жасалуы тиіс; осы жаңартуда ER, C4 Context, C4 Container және Strategy бөлігі үшін SVG визуалдары қосылды; сәйкес PNG экспорттары әлі жаңартылуы керек.
