PRAGMA foreign_keys = ON;

-- 1. Специализации
CREATE TABLE specializations (
    id   INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE
);

-- 2. Сотрудники (мягкое удаление через dismissal_date)
CREATE TABLE employees (
    id                INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name         TEXT NOT NULL,
    specialization_id INTEGER REFERENCES specializations(id),
    hire_date         TEXT NOT NULL DEFAULT (date('now')),
    dismissal_date    TEXT,
    salary_percent    REAL NOT NULL DEFAULT 0
                      CHECK (salary_percent >= 0 AND salary_percent <= 100),
    CHECK (dismissal_date IS NULL OR dismissal_date >= hire_date)
);

-- 3. Категории услуг
CREATE TABLE service_categories (
    id   INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE
);

-- 4. Услуги
CREATE TABLE services (
    id               INTEGER PRIMARY KEY AUTOINCREMENT,
    category_id      INTEGER NOT NULL REFERENCES service_categories(id),
    name             TEXT NOT NULL,
    duration_minutes INTEGER NOT NULL CHECK (duration_minutes > 0),
    price            REAL NOT NULL CHECK (price >= 0)
);

-- 5. Записи на приём
CREATE TABLE appointments (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    employee_id INTEGER NOT NULL REFERENCES employees(id),
    service_id  INTEGER NOT NULL REFERENCES services(id),
    client_name TEXT NOT NULL,
    start_time  TEXT NOT NULL,
    end_time    TEXT NOT NULL,
    status      TEXT NOT NULL DEFAULT 'planned'
                CHECK (status IN ('planned','completed','cancelled')),
    CHECK (end_time > start_time)
);

-- 6. Выполненные услуги (снимок цены и процента на момент выполнения)
CREATE TABLE performed_services (
    id                INTEGER PRIMARY KEY AUTOINCREMENT,
    appointment_id    INTEGER REFERENCES appointments(id),
    employee_id       INTEGER NOT NULL REFERENCES employees(id),
    service_id        INTEGER NOT NULL REFERENCES services(id),
    performed_at      TEXT NOT NULL DEFAULT (datetime('now')),
    price_at_moment   REAL NOT NULL CHECK (price_at_moment >= 0),
    percent_at_moment REAL NOT NULL CHECK (percent_at_moment >= 0 AND percent_at_moment <= 100),
    accrued_amount    REAL NOT NULL CHECK (accrued_amount >= 0)
);

-- ===================== ТЕСТОВЫЕ ДАННЫЕ =====================

INSERT INTO specializations (name) VALUES
('Терапевт'), ('Хирург'), ('Ортодонт'), ('Имплантолог');

INSERT INTO employees (full_name, specialization_id, hire_date, dismissal_date, salary_percent) VALUES
('Иванов Иван Иванович', 1, '2020-01-15', NULL, 30),
('Петрова Анна Сергеевна', 2, '2019-05-10', NULL, 35),
('Сидоров Олег Павлович', 3, '2021-09-01', NULL, 25),
('Кузнецова Мария Львовна', 4, '2018-03-20', '2024-06-30', 40);  -- уволена

INSERT INTO service_categories (name) VALUES
('Имплантация'), ('Терапевтическая стоматология'), ('Хирургическая стоматология');

INSERT INTO services (category_id, name, duration_minutes, price) VALUES
(2, 'Лечение кариеса', 60, 3500),
(2, 'Профессиональная чистка', 45, 2500),
(3, 'Удаление зуба', 30, 4000),
(1, 'Установка импланта', 120, 35000),
(2, 'Пломбирование каналов', 90, 7000);

INSERT INTO appointments (employee_id, service_id, client_name, start_time, end_time, status) VALUES
(1, 1, 'Смирнов А.А.', '2025-01-10 10:00', '2025-01-10 11:00', 'completed'),
(2, 3, 'Волкова Е.И.', '2025-01-10 12:00', '2025-01-10 12:30', 'completed'),
(3, 2, 'Никитин П.Р.', '2025-01-11 09:00', '2025-01-11 09:45', 'planned'),
(1, 5, 'Орлова Т.В.', '2025-01-12 14:00', '2025-01-12 15:30', 'planned');

INSERT INTO performed_services (appointment_id, employee_id, service_id, performed_at, price_at_moment, percent_at_moment, accrued_amount) VALUES
(1, 1, 1, '2025-01-10 11:00', 3500, 30, 1050),
(2, 2, 3, '2025-01-10 12:30', 4000, 35, 1400);