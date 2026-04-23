DROP DATABASE IF EXISTS gym_management;
CREATE DATABASE gym_management;
USE gym_management;

-- Table 1: members
-- Stores personal information of all gym members
CREATE TABLE members (
    member_id   INT  AUTO_INCREMENT PRIMARY KEY,
    name_ VARCHAR(100)  NOT NULL,
    phone  VARCHAR(15) NOT NULL UNIQUE,
    email  VARCHAR(100) NOT NULL UNIQUE,
    gender  VARCHAR(10) NOT NULL DEFAULT 'Other',
    join_date DATE  NOT NULL DEFAULT (CURRENT_DATE)
);

-- Table 2: trainers
-- Stores trainer profiles including specialization and salary
CREATE TABLE trainers (
    trainer_id  INT  AUTO_INCREMENT PRIMARY KEY,
    name_   VARCHAR(100)  NOT NULL,
    specialization  VARCHAR(100)  NOT NULL,
    phone VARCHAR(15)   NOT NULL UNIQUE,
    salary  DECIMAL(10,2) NOT NULL DEFAULT 0.00
);

-- Table 3: membership_plans
-- Defines available plans with duration and pricing
CREATE TABLE membership_plans (
    plan_id  INT AUTO_INCREMENT PRIMARY KEY,
    plan_name  VARCHAR(100)  NOT NULL,
    duration_months  INT NOT NULL CHECK (duration_months > 0),
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0)
);

-- Table 4: subscriptions
-- Links members to their chosen plan; tracks start/end dates and status
CREATE TABLE subscriptions (
    subscription_id  INT AUTO_INCREMENT PRIMARY KEY,
    member_id  INT  NOT NULL,
    plan_id  INT  NOT NULL,
    start_date  DATE  NOT NULL,
    end_date  DATE  NOT NULL,
    status VARCHAR(20)  NOT NULL DEFAULT 'Active',
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (plan_id) REFERENCES membership_plans(plan_id)
);

-- Table 5: trainer_assignments
-- Resolves the M:N relationship between members and trainers
CREATE TABLE trainer_assignments (
    assignment_id  INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    trainer_id INT NOT NULL,
    assigned_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    FOREIGN KEY (member_id)  REFERENCES members(member_id),
    FOREIGN KEY (trainer_id) REFERENCES trainers(trainer_id)
);
ALTER TABLE trainer_assignments ADD COLUMN notes VARCHAR(255) DEFAULT NULL;
ALTER TABLE members MODIFY COLUMN phone VARCHAR(20) NOT NULL;
ALTER TABLE membership_plans ADD COLUMN discount DECIMAL(5,2) DEFAULT 0.00;
ALTER TABLE subscriptions MODIFY COLUMN status VARCHAR(30) NOT NULL DEFAULT 'Active';

DESCRIBE members;
DESCRIBE trainers;
DESCRIBE membership_plans;
DESCRIBE subscriptions;
DESCRIBE trainer_assignments;

SHOW COLUMNS FROM members;
SHOW COLUMNS FROM subscriptions;

DROP TABLE IF EXISTS temp_log;

-- members (8 rows)
INSERT INTO members (name_, phone, email, gender, join_date) VALUES
('Ahmed Khan',   '03001234567', 'ahmed@gmail.com',  'Male',   '2024-01-10'),
('Sara Ali',     '03111234567', 'sara@gmail.com',   'Female', '2024-02-15'),
('Bilal Raza',   '03211234567', 'bilal@gmail.com',  'Male',   '2024-03-05'),
('Nida Hussain', '03311234567', 'nida@gmail.com',   'Female', '2024-04-20'),
('Usman Tariq',  '03451234567', 'usman@gmail.com',  'Male',   '2024-05-01'),
('Zara Sheikh',  '03001239876', 'zara@gmail.com',   'Female', '2024-06-18'),
('Hamza Iqbal',  '03211239876', 'hamza@gmail.com',  'Male',   '2024-07-22'),
('Amna Malik',   '03111239876', 'amna@gmail.com',   'Female', '2024-08-30');

-- trainers (5 rows)
INSERT INTO trainers (name_, specialization, phone, salary) VALUES
('Coach Tariq',   'Weight Training',    '03009876543', 60000.00),
('Coach Sana',    'Yoga & Flexibility', '03119876543', 55000.00),
('Coach Faisal',  'Cardio & HIIT',      '03219876543', 58000.00),
('Coach Mehwish', 'Nutrition & Diet',   '03319876543', 52000.00),
('Coach Adeel',   'CrossFit',           '03459876543', 65000.00);

-- membership_plans (5 rows)
INSERT INTO membership_plans (plan_name, duration_months, price) VALUES
('Basic Monthly',       1,   2500.00),
('Standard Quarterly',  3,   6500.00),
('Premium Half-Year',   6,  11000.00),
('Gold Annual',        12,  18000.00),
('Student Monthly',     1,   1800.00);

-- subscriptions (8 rows)
INSERT INTO subscriptions (member_id, plan_id, start_date, end_date, status) VALUES
(1, 2, '2024-01-10', '2024-04-10', 'Expired'),
(2, 4, '2024-02-15', '2025-02-15', 'Active'),
(3, 1, '2024-03-05', '2024-04-05', 'Expired'),
(4, 3, '2024-04-20', '2024-10-20', 'Active'),
(5, 5, '2024-05-01', '2024-06-01', 'Expired'),
(6, 4, '2024-06-18', '2025-06-18', 'Active'),
(7, 2, '2024-07-22', '2024-10-22', 'Active'),
(8, 1, '2024-08-30', '2024-09-30', 'Expired');

-- trainer_assignments (6 rows)
INSERT INTO trainer_assignments (member_id, trainer_id, assigned_date) VALUES
(1, 1, '2024-01-10'),
(2, 2, '2024-02-15'),
(3, 3, '2024-03-05'),
(4, 4, '2024-04-20'),
(5, 1, '2024-05-01'),
(6, 5, '2024-06-18');

SET SQL_SAFE_UPDATES = 0;
UPDATE membership_plans
SET price = 20000.00
WHERE plan_name = 'Gold Annual';

UPDATE trainers
SET salary = 70000.00
WHERE name_ = 'Coach Adeel';

UPDATE subscriptions
SET status = 'Expired'
WHERE end_date < CURDATE();

-- Remove a specific trainer assignment
DELETE FROM trainer_assignments
WHERE assignment_id = 6;

-- Remove subscriptions that expired more than 1 year ago
DELETE FROM subscriptions
WHERE status = 'Expired'
  AND end_date < DATE_SUB(CURDATE(), INTERVAL 1 YEAR);

-- Query 1
SELECT * FROM members;

-- Query 2
SELECT name_, email, phone FROM members;

-- Query 3
SELECT * FROM subscriptions
WHERE status = 'Active';

-- Query 4
SELECT name_, join_date
FROM members
ORDER BY join_date DESC;

-- Query 5
SELECT plan_name, price
FROM membership_plans
ORDER BY price DESC
LIMIT 3;

-- Query 6
SELECT * FROM members
WHERE name_ LIKE 'A%';

-- Query 7
SELECT
    COUNT(*) AS total_plans,
    AVG(price) AS average_price,
    MAX(price) AS max_price,
    MIN(price) AS min_price
FROM membership_plans;

-- Query 8
SELECT
    mp.plan_name,
    COUNT(s.subscription_id) AS total_subscribers
FROM membership_plans mp
JOIN subscriptions s ON mp.plan_id = s.plan_id
GROUP BY mp.plan_name;

-- Query 9
SELECT
    t.name_ AS trainer_name,
    COUNT(ta.member_id) AS total_members
FROM trainers t
JOIN trainer_assignments ta ON t.trainer_id = ta.trainer_id
GROUP BY t.name_
HAVING COUNT(ta.member_id) > 1;

-- Query 10
SELECT
    m.name_ AS member_name,
    mp.plan_name,
    s.start_date,
    s.end_date,
    s.status
FROM members m
INNER JOIN subscriptions s ON m.member_id = s.member_id
INNER JOIN membership_plans mp ON s.plan_id   = mp.plan_id;

-- Query 11:
SELECT
    m.name_ AS member_name,
    t.name_  AS trainer_name,
    t.specialization
FROM members m
LEFT JOIN trainer_assignments ta ON m.member_id  = ta.member_id
LEFT JOIN trainers t ON ta.trainer_id = t.trainer_id;

-- Query 12
SELECT name_, email
FROM members
WHERE member_id IN (
    SELECT member_id
    FROM subscriptions
    WHERE plan_id = (
        SELECT plan_id
        FROM membership_plans
        ORDER BY price DESC
        LIMIT 1
    )
);