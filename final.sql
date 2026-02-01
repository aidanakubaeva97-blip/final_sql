/*список клиентов с непрерывной историей за год, то есть каждый месяц на регулярной 
основе без пропусков за указанный годовой период, средний чек за период с 01.06.2015 по 01.06.2016, 
средняя сумма покупок за месяц, количество всех операций по клиенту за период;*/


WITH monthly AS (
    SELECT
        tr.ID_client,
        MONTH(tr.date_new) AS month,
        SUM(tr.Sum_payment) AS month_sum,
        COUNT(*) AS month_count
    FROM transactions tr
    WHERE tr.date_new >= DATE '2015-06-01'
      AND tr.date_new <  DATE '2016-06-01'
    GROUP BY tr.ID_client, MONTH(tr.date_new)
),
clients AS (
    SELECT
        ID_client
    FROM monthly
    GROUP BY ID_client
    HAVING COUNT(DISTINCT month) = 12
)
SELECT
    m.ID_client,
    AVG(m.month_sum) AS avg_month_sum,           
    SUM(m.month_sum) / SUM(m.month_count) AS avg_check,
	SUM(m.month_count) AS total_transactions 
FROM monthly m
JOIN clients c
    ON m.ID_client = c.ID_client
GROUP BY m.ID_client;


/*информацию в разрезе месяцев:
средняя сумма чека в месяц;
среднее количество операций в месяц;
среднее количество клиентов, которые совершали операции;
долю от общего количества операций за год и долю в месяц от общей суммы операций;
вывести % соотношение M/F/NA в каждом месяце с их долей затрат;
 */

WITH year_stats AS (
    SELECT
        COUNT(Id_check) AS total_tr_year,
        SUM(Sum_payment) AS total_sum_year
    FROM transactions
    WHERE date_new >= '2015-06-01'
      AND date_new <  '2016-06-01'
)
SELECT
    MONTH(tr.date_new) AS month,
    SUM(tr.Sum_payment) / COUNT(tr.Id_check) AS avg_check_month,
    COUNT(tr.Id_check) AS tr_count_month,
    COUNT(DISTINCT tr.ID_client) AS clients_count_month,
    COUNT(tr.Id_check) / MAX(ys.total_tr_year) AS tr_share_year,
    SUM(tr.Sum_payment) / MAX(ys.total_sum_year) AS sum_share_year

FROM transactions AS tr
CROSS JOIN year_stats AS ys
WHERE tr.date_new >= '2015-06-01'
  AND tr.date_new <  '2016-06-01'
GROUP BY MONTH(tr.date_new);

/*возрастные группы клиентов с шагом 10 лет и отдельно клиентов, у которых нет данной информации, 
с параметрами сумма и количество операций за весь период, и поквартально - средние показатели и %.*/

WITH age_tr AS (
    SELECT
        tr.ID_client,
        tr.Id_check,
        tr.Sum_payment,
        YEAR(tr.date_new) AS year,
        QUARTER(tr.date_new) AS quarter,
        CASE
            WHEN c.Age IS NULL THEN 'NA'
            WHEN c.Age < 10 THEN '0–9'
            WHEN c.Age < 20 THEN '10–19'
            WHEN c.Age < 30 THEN '20–29'
            WHEN c.Age < 40 THEN '30–39'
            WHEN c.Age < 50 THEN '40–49'
            WHEN c.Age < 60 THEN '50–59'
            ELSE '60+'
        END AS age_group
    FROM transactions tr
    LEFT JOIN customers c
        ON tr.ID_client = c.Id_client
    WHERE tr.date_new >= '2015-06-01'
      AND tr.date_new <  '2016-06-01'
)
SELECT
    age_group,
    COUNT(Id_check) AS total_operations,
    SUM(Sum_payment) AS total_sum
FROM age_tr
GROUP BY age_group
ORDER BY age_group;

