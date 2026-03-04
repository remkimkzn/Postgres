-- Выбирает имена и возраст лиц, проживающих в Казани.
SELECT name, age
FROM person
WHERE address = 'Kazan';

-- Выбирает имена и возраст женщин, проживающих в Казани, упорядоченных по имени.
SELECT name, age
FROM person
WHERE address = 'Kazan' AND gender = 'female'
ORDER BY name;

-- Выбирает названия пиццерий и их рейтинг, где рейтинг находится между 3.5 и 5, упорядоченных по рейтингу.
SELECT name, rating
FROM pizzeria
WHERE rating >= 3.5 AND rating <= 5
ORDER BY rating;

-- То же, что и предыдущий запрос, но использует оператор BETWEEN для указания диапазона рейтинга.
SELECT name, rating
FROM pizzeria
WHERE rating BETWEEN 3.5 AND 5
ORDER BY rating;

-- Выбирает уникальные ID людей, которые посещали пиццерии в период с 2022-01-06 по 2022-01-09 или посетили пиццерию с ID 2, упорядоченных по убыванию ID.
SELECT DISTINCT person_id
FROM person_visits
WHERE (visit_date BETWEEN '2022-01-06' AND '2022-01-09') OR (pizzeria_id = '2')
ORDER BY person_id DESC;

-- Формирует строку с информацией о каждом человеке (имя, возраст, пол, адрес) и упорядочивает результаты по этой информации в алфавитном порядке.
SELECT CONCAT(name, ' (age:', age, ',gender:''', gender, ''',address:''', address, ''')') AS person_information
FROM person
ORDER BY person_information ASC;

-- Выбирает имя человека, который сделал заказ на определённое меню (ID 13, 14 или 18) в указанную дату (2022-01-07).
SELECT (SELECT name FROM person WHERE person.id = person_order.person_id) AS name
FROM person_order
WHERE (menu_id = '13' OR menu_id = '14' OR menu_id = '18') AND (order_date = '2022-01-07');

-- То же, что и выше, но также добавляет столбец "check_name", равный 'true', если имя равно 'Denis', иначе 'false'.
SELECT 
    (SELECT name FROM person WHERE person.id = person_order.person_id) AS name,
    CASE
        WHEN (SELECT name FROM person WHERE person.id = person_order.person_id) = 'Denis' THEN 'true'
        ELSE 'false'
    END AS check_name
FROM 
    person_order
WHERE 
    (menu_id = '13' OR menu_id = '14' OR menu_id = '18') AND (order_date = '2022-01-07');

-- Разбивает возраст людей на три интервала: [10, 20], (20, 24), остальные и выводит информацию с категорией.
SELECT id, name,
       CASE
           WHEN (age >= '10' AND age <= '20') THEN 'interval #1'
           WHEN (age > '20' AND age < '24') THEN 'interval #2'
           ELSE 'interval #3'
       END interval_info
FROM person
ORDER BY interval_info ASC;

-- Выводит все записи из таблицы person_order, где ID чётный, упорядоченный по возрастанию ID.
SELECT *
FROM person_order
WHERE id % 2 = '0'
ORDER BY id ASC;

-- Выбирает имя человека и название пиццерии, которую они посещали в период с 2022-01-07 по 2022-01-09, упорядоченные по имени человека и названию пиццерии.
SELECT (SELECT name FROM person WHERE person.id = pv.person_id) AS person_name,
       (SELECT name FROM pizzeria WHERE pizzeria.id = pv.pizzeria_id) AS pizzeria_name
FROM (SELECT person_id, pizzeria_id FROM person_visits WHERE visit_date BETWEEN '2022-01-07' AND '2022-01-09') AS pv
ORDER BY person_name ASC, pizzeria_name DESC;

-- Объединяет ID и название объектов (пиццы и людей) и упорядочивает по ID и названию.
SELECT id AS object_id,
       pizza_name AS object_name
FROM menu
UNION ALL
SELECT id AS object_id,
       name AS object_name
FROM person
ORDER BY object_id, object_name;

-- То же, что и выше, но объединяет только названия объектов.
SELECT pizza_name AS object_name
FROM menu
UNION ALL
SELECT name AS object_name
FROM person
ORDER BY object_name;

-- Объединяет названия пицц из одной таблицы, исключая дубликаты.
SELECT pizza_name
FROM menu
UNION
SELECT pizza_name
FROM menu
ORDER BY pizza_name DESC;

-- Находит общие строки между таблицами person_order и person_visits по дате и ID человека.
SELECT order_date AS action_date,
       person_id
FROM person_order
INTERSECT
SELECT visit_date,
       person_id
FROM person_visits
ORDER BY action_date, person_id DESC;

-- Выбирает ID людей, которые делали заказы 2022-01-07, исключая тех, кто посещал пиццерии в тот же день.
SELECT person_id
FROM person_order
WHERE order_date = '2022-01-07'
EXCEPT ALL
SELECT person_id
FROM person_visits
WHERE visit_date = '2022-01-07';

-- Создаёт декартово произведение всех людей и пиццерий.
SELECT person.id,
       person.name,
       age,
       gender,
       address,
       pizzeria.id,
       pizzeria.name,
       rating
FROM person
CROSS JOIN pizzeria
ORDER BY person.id, pizzeria.id;

-- Находит общие строки между таблицами person_order и person_visits по дате и имени человека.
SELECT order_date AS action_date,
       person.name AS person_name
FROM person_order
JOIN person ON person_id = person.id
INTERSECT
SELECT visit_date,
       person.name
FROM person_visits
JOIN person ON person_id = person.id
ORDER BY action_date, person_name DESC;

-- Выбирает дату заказа и форматированную информацию о клиенте.
SELECT order_date,
       CONCAT(person.name, '(age:', person.age, ')') AS person_information
FROM person_order
JOIN person ON person_id = person.id
ORDER BY order_date, person_information;

-- То же, что и выше, но использует NATURAL JOIN вместо явного указания условий соединения.
SELECT order_date,
       CONCAT(person.name, '(age:', person.age, ')') AS person_information
FROM person_order
NATURAL JOIN (
    SELECT name,
           age,
           id AS person_id
    FROM person
) AS person
ORDER BY order_date, person_information;

-- Выбирает пиццерии, которые никто не посещал.
SELECT name
FROM pizzeria
WHERE id NOT IN (
    SELECT pizzeria_id
    FROM person_visits
);

-- То же, что и выше, но использует NOT EXISTS вместо NOT IN.
SELECT name
FROM pizzeria pi
WHERE NOT EXISTS (
    SELECT pv.pizzeria_id
    FROM person_visits pv
    WHERE pv.pizzeria_id = pi.id
);

-- Выбирает имя человека, название пиццы и пиццерии, где были сделаны заказы, упорядоченные по имени, названию пиццы и пиццерии.
SELECT p.name AS "person_name",
       m.pizza_name,
       pizz.name AS "pizzeria_name"
FROM person_order po
JOIN person p ON p.id = po.person_id
JOIN menu m ON po.menu_id = m.id
JOIN pizzeria pizz ON m.pizzeria_id = pizz.id
ORDER BY 1, 2, 3;

-- Выбирает пиццерии, которые не имеют ни одного посещения.
SELECT pizzeria.name,
       pizzeria.rating
FROM pizzeria
LEFT JOIN person_visits ON person_visits.pizzeria_id = pizzeria.id
WHERE person_visits.id IS NULL;

-- Определяет даты, когда конкретные люди (ID 1 и 2) не посещали пиццерии.
SELECT missing_date::date
FROM generate_series('2022-01-01', '2022-01-10', INTERVAL '1 day') AS missing_date
LEFT JOIN (
    SELECT person_id,
           visit_date
    FROM person_visits
    WHERE person_id = 1 OR person_id = 2
) AS visits ON missing_date = visit_date
WHERE visits.visit_date IS NULL;

-- Комбинированный запрос, показывающий данные о людях, посещениях и пиццериях с использованием FULL JOIN.
SELECT (
    CASE
        WHEN person.name IS NULL THEN '-'
        ELSE person.name
    END
) AS person_name,
visits.visit_date,
(
    CASE
        WHEN pizzeria.name IS NULL THEN '-'
        ELSE pizzeria.name
    END
) AS pizzeria_name
FROM person
FULL JOIN (
    SELECT visit_date,
           person_id,
           pizzeria_id
    FROM person_visits
    WHERE visit_date BETWEEN '2022-01-01' AND '2022-01-03'
) AS visits ON visits.person_id = person.id
FULL JOIN pizzeria ON pizzeria.id = visits.pizzeria_id
ORDER BY person_name, visit_date, pizzeria_name;

-- Использует CTE для поиска дат, когда люди (ID 1 и 2) не посещали пиццерии.
WITH cte_date AS (
    SELECT missing_date::date
    FROM generate_series('2022-01-01', '2022-01-10', INTERVAL '1 day') AS missing_date
)
SELECT missing_date
FROM cte_date
LEFT JOIN (
    SELECT person_id,
           visit_date
    FROM person_visits
    WHERE person_id = 1 OR person_id = 2
) AS visits ON missing_date = visit_date
WHERE visits.visit_date IS NULL;

-- Выбирает названия пицц, пиццерии и цены на них, где пицца — «mushroom pizza» или «pepperoni pizza», упорядоченные по названию и цене.
SELECT pizza_name,
       pizzeria.name AS pizzeria_name,
       price
FROM menu
JOIN pizzeria ON menu.pizzeria_id = pizzeria.id
WHERE pizza_name = 'mushroom pizza' OR pizza_name = 'pepperoni pizza'
ORDER BY pizza_name, pizzeria_name;

-- Выбирает имена женщин старше 25 лет, упорядоченные по имени.
SELECT name
FROM person
WHERE gender = 'female' AND age > 25
ORDER BY name;

-- Выбирает названия пицц и пиццерии, где заказывали пользователи с ID 1 и 4, упорядоченные по названию пиццы и пиццерии.
SELECT pizza_name,
       pizzeria.name AS pizzeria_name
FROM menu
JOIN person_order ON person_order.menu_id = menu.id
JOIN pizzeria ON pizzeria.id = menu.pizzeria_id
WHERE person_id = 1 OR person_id = 4
ORDER BY pizza_name, pizzeria_name;

-- Выбирает пиццерии, где Андрей посещал, но не делал заказы.
SELECT pizzeria.name
FROM pizzeria
JOIN person_visits ON person_visits.pizzeria_id = pizzeria.id
JOIN person ON person_visits.person_id = person.id
WHERE person.name = 'Andrey'
EXCEPT
SELECT pizzeria.name
FROM pizzeria
JOIN menu ON menu.pizzeria_id = pizzeria.id
JOIN person_order ON person_order.menu_id = menu.id
JOIN person ON person_order.person_id = person.id
WHERE person.name = 'Andrey';

-- Выбирает названия пиццерий, где мужчины и женщины посещали разные места, объединяя результаты через UNION.
WITH women AS (
    SELECT p.name AS pizzeria_name
    FROM pizzeria p
    JOIN person_visits pv ON pv.pizzeria_id = p.id
    JOIN person ON person.id = pv.person_id
    WHERE person.gender = 'female'
),
men AS (
    SELECT p.name AS pizzeria_name
    FROM pizzeria p
    JOIN person_visits pv ON pv.pizzeria_id = p.id
    JOIN person ON person.id = pv.person_id
    WHERE person.gender = 'male'
),
women_except_men AS (
    SELECT * FROM women EXCEPT ALL SELECT * FROM men
),
men_except_women AS (
    SELECT * FROM men EXCEPT ALL SELECT * FROM women
)
SELECT * FROM women_except_men
UNION ALL
SELECT * FROM men_except_women
ORDER BY pizzeria_name;

-- Выбирает названия пиццерий, где мужчины и женщины делали разные заказы, объединяя результаты через UNION.
WITH women_orders AS (
    SELECT p.name AS pizzeria_name
    FROM pizzeria p
    JOIN menu m ON p.id = m.pizzeria_id
    JOIN person_order po ON m.id = po.menu_id
    JOIN person pe ON po.person_id = pe.id
    WHERE pe.gender = 'female'
),
men_orders AS (
    SELECT p.name AS pizzeria_name
    FROM pizzeria p
    JOIN menu m ON p.id = m.pizzeria_id
    JOIN person_order po ON m.id = po.menu_id
    JOIN person pe ON po.person_id = pe.id
    WHERE pe.gender = 'male'
),
women_except_men AS (
    SELECT * FROM women_orders EXCEPT SELECT * FROM men_orders
),
men_except_women AS (
    SELECT * FROM men_orders EXCEPT SELECT * FROM women_orders
)
SELECT pizzeria_name FROM women_except_men
UNION
SELECT pizzeria_name FROM men_except_women
ORDER BY pizzeria_name;

-- Вставляет новую запись в таблицу menu.
INSERT INTO menu (id, pizzeria_id, pizza_name, price)
VALUES (19, 2, 'greek pizza', 800);

-- Вставляет ещё одну запись в таблицу menu, автоматически вычисляя максимальный ID и ID пиццерии.
INSERT INTO menu (id, pizzeria_id, pizza_name, price)
VALUES (
    (SELECT MAX(id) + 1 FROM menu),
    (SELECT id FROM pizzeria WHERE name = 'Dominos'),
    'sicilian pizza',
    900
);

-- Аналогично предыдущему, но вставляет данные в таблицу person_visits.
INSERT INTO person_visits (id, pizzeria_id, person_id, visit_date)
VALUES (
    (SELECT MAX(id) + 1 FROM person_visits),
    (SELECT id FROM pizzeria WHERE name = 'Dominos'),
    (SELECT id FROM person WHERE name = 'Denis'),
    '2022-02-24'
);

-- То же, что и выше, но для пользователя Irina.
INSERT INTO person_visits (id, pizzeria_id, person_id, visit_date)
VALUES (
    (SELECT MAX(id) + 1 FROM person_visits),
    (SELECT id FROM pizzeria WHERE name = 'Dominos'),
    (SELECT id FROM person WHERE name = 'Irina'),
    '2022-02-24'
);

-- Вставляет новые записи в таблицу person_order.
INSERT INTO person_order (id, person_id, menu_id, order_date)
VALUES (
    (SELECT MAX(id) + 1 FROM person_order),
    (SELECT id FROM person WHERE name = 'Denis'),
    (SELECT id FROM menu WHERE pizza_name = 'sicilian pizza'),
    '2022-02-24'
);

-- То же, что и выше, но для пользователя Irina.
INSERT INTO person_order (id, person_id, menu_id, order_date)
VALUES (
    (SELECT MAX(id) + 1 FROM person_order),
    (SELECT id FROM person WHERE name = 'Irina'),
    (SELECT id FROM menu WHERE pizza_name = 'sicilian pizza'),
    '2022-02-24'
);

-- Обновляет цену на пиццу 'greek pizza', снижая её на 10%.
UPDATE menu
SET price = price * 0.9
WHERE pizza_name = 'greek pizza';

-- Вставляет новые записи в таблицу person_order для всех пользователей.
INSERT INTO person_order (id, person_id, menu_id, order_date)
SELECT p.id + (SELECT MAX(id) FROM person_order),
       p.id,
       (SELECT id FROM menu WHERE pizza_name = 'greek pizza'),
       '2022-02-25'
FROM person p;

-- Удаляет записи из таблицы person_order, где дата заказа равна '2022-02-25'.
DELETE FROM person_order
WHERE order_date = '2022-02-25';

-- Удаляет записи из таблицы menu, где название пиццы — 'greek pizza'.
DELETE FROM menu
WHERE pizza_name = 'greek pizza';

-- Создаёт представление для женщин.
CREATE VIEW v_person_female AS
SELECT name
FROM person
WHERE gender = 'female'
ORDER BY name;

-- Создаёт представление для мужчин.
CREATE VIEW v_person_male AS
SELECT name
FROM person
WHERE gender = 'male'
ORDER BY name;

-- Объединяет оба представления и сортирует результаты по имени.
SELECT * FROM v_person_female
UNION
SELECT * FROM v_person_male
ORDER BY name;

-- Создаёт представление с генерируемыми датами.
CREATE VIEW v_generated_dates AS
SELECT generated_date::date
FROM generate_series('2022-01-01', '2022-01-31', INTERVAL '1 day') AS generated_date
ORDER BY generated_date;

-- Находит пропущенные даты посещений.
SELECT gd.generated_date AS missing_date
FROM v_generated_dates gd
LEFT JOIN person_visits pv ON gd.generated_date = pv.visit_date
WHERE pv.visit_date IS NULL
ORDER BY missing_date;

-- Создаёт представление для симметрической разности множеств.
CREATE VIEW v_symmetric_union AS
WITH R AS (
    SELECT person_id
    FROM person_visits
    WHERE visit_date = '2022-01-02'
),
S AS (
    SELECT person_id
    FROM person_visits
    WHERE visit_date = '2022-01-06'
)
SELECT * FROM R
EXCEPT
SELECT * FROM S
UNION
SELECT * FROM S
EXCEPT
SELECT * FROM R;

-- Создаёт представление с учётом скидок.
CREATE VIEW v_price_with_discount AS
SELECT name,
       pizza_name,
       price,
       (price * 0.9)::integer AS discount_price
FROM person_order
JOIN menu ON menu.id = person_order.menu_id
JOIN person ON person.id = person_order.person_id
ORDER BY name, pizza_name;

-- Создаёт материализованное представление.
CREATE MATERIALIZED VIEW mv_dmitriy_visits_and_eats AS
SELECT pizzeria.name AS pizzeria_name
FROM person_visits
JOIN person ON person_visits.person_id = person.id
JOIN pizzeria ON pizzeria.id = person_visits.pizzeria_id
JOIN menu ON menu.pizzeria_id = pizzeria.id
WHERE visit_date = '2022-01-08' AND price < 800
ORDER BY pizzeria_name;

-- Добавляет новое посещение Дмитрия.
INSERT INTO person_visits
VALUES (
    (SELECT MAX(id) + 1 FROM person_visits),
    (SELECT id FROM person WHERE name = 'Dmitriy'),
    (SELECT MAX(pz.id) FROM pizzeria pz JOIN menu m ON pz.id = m.pizzeria_id WHERE m.price < 800),
    '2022-01-08'
);

-- Обновляет материализованное представление.
REFRESH MATERIALIZED VIEW mv_dmitriy_visits_and_eats;

-- Удаляет созданные представления и материализованное представление.
DROP VIEW v_generated_dates;
DROP VIEW v_person_female;
DROP VIEW v_person_male;
DROP VIEW v_price_with_discount;
DROP VIEW v_symmetric_union;
DROP MATERIALIZED VIEW mv_dmitriy_visits_and_eats;

-- Создаёт индексы для повышения производительности.
CREATE INDEX idx_menu_pizzeria_id ON menu(pizzeria_id);
CREATE INDEX idx_person_order_menu_id ON person_order(menu_id);
CREATE INDEX idx_person_order_person_id ON person_order(person_id);
CREATE INDEX idx_person_visits_pizzeria_id ON person_visits(pizzeria_id);
CREATE INDEX idx_person_visits_person_id ON person_visits(person_id);

-- Проверяет выполнение запроса с отключенными последовательными сканами.
SET enable_seqscan = OFF;
EXPLAIN ANALYZE
SELECT m.pizza_name,
       pi.name
FROM menu m
JOIN pizzeria pi ON m.pizzeria_id = pi.id;

-- Включает последовательные сканы.
SET enable_seqscan = ON;

-- Создаёт индекс по верхнему регистру имени.
CREATE INDEX idx_person_name ON person(UPPER(name));

-- Проверяет выполнение запроса с отключенными последовательными сканами.
SET enable_seqscan = OFF;
EXPLAIN ANALYZE
SELECT name
FROM person
WHERE UPPER(name) = 'DMITRIY';

-- Включает последовательные сканы.
SET enable_seqscan = ON;

-- Создаёт составной индекс.
CREATE INDEX idx_person_order_multi ON person_order(person_id, menu_id, order_date);

-- Проверяет выполнение запроса с отключенными последовательными сканами.
SET enable_seqscan = OFF;
EXPLAIN ANALYZE
SELECT person_id,
       menu_id,
       order_date
FROM person_order
WHERE person_id = 8 AND menu_id = 19;

-- Включает последовательные сканы.
SET enable_seqscan = ON;

-- Создаёт уникальный индекс.
CREATE UNIQUE INDEX idx_menu_unique ON menu(pizzeria_id, pizza_name);

-- Проверяет выполнение запроса с отключенными последовательными сканами.
SET enable_seqscan = OFF;
EXPLAIN ANALYZE
SELECT m.pizza_name,
       pi.name
FROM menu m
JOIN pizzeria pi ON m.pizzeria_id = pi.id;

-- Включает последовательные сканы.
SET enable_seqscan = ON;

-- Создаёт фильтрованный индекс.
CREATE INDEX idx_person_order_order_date ON person_order(person_id, menu_id)
WHERE order_date = '2022-01-01';

-- Проверяет выполнение запроса с отключенными последовательными сканами.
SET enable_seqscan = OFF;
EXPLAIN ANALYZE
SELECT person_id,
       menu_id,
       order_date
FROM person_order
WHERE order_date = '2022-01-01';

-- Включает последовательные сканы.
SET enable_seqscan = ON;

-- Создаёт уникальный индекс по рейтингу и ID.
CREATE UNIQUE INDEX idx_1 ON pizzeria(rating ASC, id ASC);

-- Проверяет выполнение запроса с отключенными последовательными сканами.
SET enable_seqscan = OFF;
EXPLAIN ANALYZE
SELECT m.pizza_name AS pizza_name,
       MAX(rating) OVER (
           PARTITION BY rating
           ORDER BY rating ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
       ) AS k
FROM menu m
INNER JOIN pizzeria pz ON m.pizzeria_id = pz.id
ORDER BY 1, 2;

-- Создаёт таблицу для хранения данных о скидках.
CREATE TABLE person_discounts (
    id SERIAL PRIMARY KEY,
    person_id BIGINT,
    pizzeria_id BIGINT,
    discount FLOAT,
    CONSTRAINT fk_person_discounts_pizzeria_id FOREIGN KEY (pizzeria_id) REFERENCES pizzeria(id),
    CONSTRAINT fk_person_discounts_person_id FOREIGN KEY (person_id) REFERENCES person(id)
);

-- Заполняет таблицу скидками на основе количества заказов.
WITH cte AS (
    SELECT po.person_id AS p_id,
           m.pizzeria_id AS pi_id,
           ROW_NUMBER() OVER(PARTITION BY po.person_id, m.pizzeria_id) AS label
    FROM person_order po
    JOIN menu m ON po.menu_id = m.id
)
INSERT INTO person_discounts(person_id, pizzeria_id, discount) (
    SELECT p_id,
           pi_id,
           CASE
               WHEN COUNT(label) = 1 THEN 10.5
               WHEN COUNT(label) = 2 THEN 22
               ELSE 33
           END AS discount
    FROM cte
    GROUP BY p_id, pi_id
);

-- Выбирает данные о клиентах, скидках и ценах.
SELECT p.name,
       m.pizza_name,
       m.price,
       (m.price - m.price * 0.01 * (pd.discount)) AS discount_price,
       pi.name AS pizzeria_name
FROM person_discounts pd
JOIN person p ON pd.person_id = p.id
JOIN pizzeria pi ON pi.id = pd.pizzeria_id
JOIN menu m ON m.pizzeria_id = pd.pizzeria_id
ORDER BY 1, 2;

-- Создаёт уникальный индекс.
CREATE UNIQUE INDEX idx_person_discounts_unique ON person_discounts(person_id, pizzeria_id);

-- Проверяет выполнение запроса с отключенными последовательными сканами.
SET enable_seqscan = OFF;
EXPLAIN ANALYZE
SELECT pizzeria_id,
       person_id
FROM person_discounts;

-- Включает последовательные сканы.
SET enable_seqscan = ON;

-- Начинает транзакцию и добавляет ограничения.
BEGIN;
ALTER TABLE person_discounts ADD CONSTRAINT ch_nn_person_id CHECK (person_id IS NOT NULL);
ALTER TABLE person_discounts ADD CONSTRAINT ch_nn_pizeria_id CHECK (pizzeria_id IS NOT NULL);
ALTER TABLE person_discounts ADD CONSTRAINT ch_nn_discount CHECK (discount IS NOT NULL);
ALTER TABLE person_discounts ALTER COLUMN discount SET DEFAULT 0;
ALTER TABLE person_discounts ADD CONSTRAINT ch_range_discount CHECK (discount BETWEEN 0 AND 100);

-- Добавляет комментарии к таблице и её столбцам.
COMMENT ON TABLE person_discounts IS 'Показывает скидки и цены в зависимости от заказов';
COMMENT ON COLUMN person_discounts.id IS 'Уникальный идентификатор';
COMMENT ON COLUMN person_discounts.pizzeria_id IS 'Идентификатор пиццерии';
COMMENT ON COLUMN person_discounts.person_id IS 'Идентификатор клиента';
COMMENT ON COLUMN person_discounts.discount IS 'Скидка в процентах';

-- Создаёт последовательность и связывает её с таблицей.
CREATE SEQUENCE seq_person_discounts AS BIGINT START 1 INCREMENT 1;
SELECT SETVAL('seq_person_discounts', (SELECT MAX(id) FROM person_discounts));
ALTER TABLE person_discounts ALTER COLUMN id SET DEFAULT (NEXTVAL('seq_person_discounts'));

-- Выполняет различные агрегатные функции над данными.
SELECT person_id,
       COUNT(person_id) AS count_of_visits
FROM person_visits
GROUP BY person_id
ORDER BY 2 DESC, 1 ASC;

-- Выполняет подсчёт посещений для каждого человека.
SELECT p.name AS name,
       COUNT(pv.person_id) AS count_of_visits
FROM person_visits pv
JOIN person p ON pv.person_id = p.id
GROUP BY name
ORDER BY 2 DESC, 1 ASC
LIMIT 4;

-- Сравнивает количество посещений и заказов по пиццериям.
(
    SELECT pi.name,
           COUNT(pi.name) AS "count",
           'visit' AS action_type
    FROM person_visits pv
    JOIN pizzeria pi ON pi.id = pv.pizzeria_id
    GROUP BY pi.name
    ORDER BY 2 DESC
    LIMIT 3
)
UNION
(
    SELECT pi.name,
           COUNT(pi.name) AS "count",
           'order' AS action_type
    FROM person_order po
    JOIN menu m ON po.menu_id = m.id
    JOIN pizzeria pi ON m.pizzeria_id = pi.id
    GROUP BY pi.name
    ORDER BY 2 DESC
    LIMIT 3
)
ORDER BY 3, 2 DESC;

-- Подсчитывает общее количество посещений и заказов по каждой пиццерии.
WITH visit_counts AS (
    SELECT p.name AS pizzeria_name,
           COUNT(p.name) AS visit_count
    FROM person_visits pv
    JOIN pizzeria p ON p.id = pv.pizzeria_id
    GROUP BY p.name
),
order_counts AS (
    SELECT p.name AS pizzeria_name,
           COUNT(p.name) AS order_count
    FROM person_order po
    JOIN menu m ON po.menu_id = m.id
    JOIN pizzeria p ON m.pizzeria_id = p.id
    GROUP BY p.name
)
SELECT COALESCE(vc.pizzeria_name, oc.pizzeria_name) AS pizzeria_name,
       COALESCE(vc.visit_count, 0) + COALESCE(oc.order_count, 0) AS total_count
FROM visit_counts vc
FULL JOIN order_counts oc ON vc.pizzeria_name = oc.pizzeria_name
ORDER BY total_count DESC, pizzeria_name ASC;

-- Выбирает людей, которые посещали пиццерии более 3 раз.
SELECT p.name,
       COUNT(p.name) AS "count_of_visits"
FROM person_visits
JOIN person p ON p.id = person_visits.person_id
GROUP BY p.name
HAVING COUNT(p.name) > 3;

-- Выводит уникальные имена людей, которые делали заказы.
SELECT DISTINCT p.name
FROM person_order po
JOIN person p ON po.person_id = p.id
ORDER BY 1;

-- Подсчитывает статистику по заказам для каждой пиццерии.
SELECT pi.name,
       COUNT(po.person_id) AS count_of_orders,
       ROUND(AVG(m.price), 2) AS average_price,
       MAX(m.price) AS max_price,
       MIN(m.price) AS min_price
FROM person_order po
JOIN menu m ON po.menu_id = m.id
JOIN pizzeria pi ON pi.id = m.pizzeria_id
GROUP BY pi.name
ORDER BY 1 ASC;

-- Вычисляет глобальный средний рейтинг пиццерий.
SELECT ROUND(AVG(rating), 4) AS global_rating
FROM pizzeria;

-- Группирует заказы по адресу и пиццерии.
SELECT p.address,
       pi.name,
       COUNT(p.name) AS count_of_orders
FROM person_order po
JOIN person p ON po.person_id = p.id
JOIN menu m ON po.menu_id = m.id
JOIN pizzeria pi ON pi.id = m.pizzeria_id
GROUP BY p.address, pi.name
ORDER BY 1, 2;

-- Выполняет сложные математические расчёты по возрасту людей.
SELECT address,
       ROUND((MAX(age) - MIN(age) / MAX(age::numeric)), 2) AS formula,
       ROUND(AVG(age), 2) AS average,
       round((MAX(age) - MIN(age) / MAX(age::numeric)), 2) > round(AVG(age), 2) AS comparison
FROM person
GROUP BY address
ORDER BY 1;

-- Выполняет тестирование уровня изоляции транзакций и блокировки.
BEGIN;
UPDATE pizzeria
SET rating = 5
WHERE name = 'Pizza Hut';
SELECT * FROM pizzeria WHERE name = 'Pizza Hut';
COMMIT;
SELECT * FROM pizzeria WHERE name = 'Pizza Hut';
SHOW TRANSACTION ISOLATION LEVEL;
BEGIN;
SELECT * FROM pizzeria WHERE name = 'Pizza Hut';
UPDATE pizzeria
SET rating = 4
WHERE name = 'Pizza Hut';
SELECT * FROM pizzeria WHERE name = 'Pizza Hut';
COMMIT;
BEGIN;
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT * FROM pizzeria WHERE name = 'Pizza Hut';
UPDATE pizzeria
SET rating = 4
WHERE name = 'Pizza Hut';
SELECT * FROM pizzeria WHERE name = 'Pizza Hut';
COMMIT;
BEGIN;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT * FROM pizzeria WHERE name = 'Pizza Hut';
UPDATE pizzeria
SET rating = 3.0
WHERE name = 'Pizza Hut';
COMMIT;
SELECT * FROM pizzeria WHERE name = 'Pizza Hut';
BEGIN;
SELECT SUM(rating) FROM pizzeria;
UPDATE pizzeria SET rating = 1 WHERE name = 'Pizza Hut';
COMMIT;
SELECT SUM(rating) FROM pizzeria;
BEGIN;
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT SUM(rating) FROM pizzeria;
UPDATE pizzeria SET rating = 5 WHERE name = 'Pizza Hut';
COMMIT;
SELECT SUM(rating) FROM pizzeria;
BEGIN;
UPDATE pizzeria SET rating = 1 WHERE id = 1;
UPDATE pizzeria SET rating = 1 WHERE id = 2;
UPDATE pizzeria SET rating = 1 WHERE id = 2;
UPDATE pizzeria SET rating = 1 WHERE id = 1;
COMMIT;

-- Создаёт таблицу для аудита изменений в таблице person.
CREATE TABLE person_audit(
    created TIMESTAMPTZ NOT NULL DEFAULT current_timestamp,
    type_event CHAR(1) NOT NULL DEFAULT 'I',
    row_id BIGINT NOT NULL,
    name VARCHAR,
    age INTEGER,
    gender VARCHAR,
    address VARCHAR,
    CONSTRAINT ch_type_event CHECK (type_event IN ('I', 'D', 'U'))
);

-- Создаёт функции и триггеры для аудита.
CREATE FUNCTION fnc_trg_person_insert_audit() RETURNS TRIGGER AS $$
BEGIN
INSERT INTO person_audit(created, type_event, row_id, name, age, gender, address)
VALUES (current_timestamp, 'I', NEW.id, NEW.name, NEW.age, NEW.gender, NEW.address);
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_person_insert_audit AFTER INSERT ON person FOR EACH ROW EXECUTE PROCEDURE fnc_trg_person_insert_audit();

-- Аналогично для UPDATE и DELETE.
CREATE OR REPLACE FUNCTION fnc_trg_person_update_audit() RETURNS TRIGGER AS $$
BEGIN
INSERT INTO person_audit(created, type_event, row_id, name, age, gender, address)
VALUES (current_timestamp, 'U', OLD.id, OLD.name, OLD.age, OLD.gender, OLD.address);
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_person_update_audit AFTER UPDATE ON person FOR EACH ROW EXECUTE FUNCTION fnc_trg_person_update_audit();

CREATE OR REPLACE FUNCTION fnc_trg_person_delete_audit() RETURNS TRIGGER AS $$
BEGIN
INSERT INTO person_audit(created, type_event, row_id, name, age, gender, address)
VALUES (current_timestamp, 'D', OLD.id, OLD.name, OLD.age, OLD.gender, OLD.address);
RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_person_delete_audit AFTER DELETE ON person FOR EACH ROW EXECUTE FUNCTION fnc_trg_person_delete_audit();

-- Вставляет данные, обновляет их и удаляет, проверяя логи в таблице audit.
INSERT INTO person (id, name, age, gender, address)
VALUES (10, 'Damir', 22, 'male', 'Irkutsk');
UPDATE person SET name = 'Bulat