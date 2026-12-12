-- 1. Проверка ключа и пропусков
SELECT
    COUNT(*)                   AS n_rows,
    COUNT(DISTINCT source_row) AS n_unique_source_row,
    COUNT(income)              AS n_income_known,
    COUNT(*) - COUNT(income)   AS n_income_null
FROM decisions;
-- 2. Исходы
SELECT action_taken, COUNT(*) AS n
FROM decisions
GROUP BY action_taken
ORDER BY action_taken;
-- 3. Доля отказов по квантильным группам дохода (4 параметра ? = границы квантилей)
SELECT
    CASE
        WHEN income <= ? THEN 1
        WHEN income <= ? THEN 2
        WHEN income <= ? THEN 3
        WHEN income <= ? THEN 4
        ELSE 5
    END AS income_group,
    COUNT(*)                                          AS n_decisions,
    SUM(CASE WHEN action_taken = 3 THEN 1 ELSE 0 END) AS n_denied,
    AVG(CASE WHEN action_taken = 3 THEN 1.0 ELSE 0.0 END) AS denial_rate
FROM decisions
WHERE action_taken IN (1, 2, 3)
  AND income IS NOT NULL
GROUP BY income_group
ORDER BY income_group;
-- 4. Доля отказов по фиксированным границам дохода
SELECT
    CASE
        WHEN income <= 0   THEN 1
        WHEN income <= 50  THEN 2
        WHEN income <= 100 THEN 3
        WHEN income <= 150 THEN 4
        WHEN income <= 250 THEN 5
        ELSE 6
    END AS income_group,
    COUNT(*)                                          AS n_decisions,
    SUM(CASE WHEN action_taken = 3 THEN 1 ELSE 0 END) AS n_denied,
    AVG(CASE WHEN action_taken = 3 THEN 1.0 ELSE 0.0 END) AS denial_rate
FROM decisions
WHERE action_taken IN (1, 2, 3)
  AND income IS NOT NULL
GROUP BY income_group
ORDER BY income_group;
-- 5. Известный и неизвестный доход
SELECT
    CASE WHEN income IS NULL THEN 'доход неизвестен' ELSE 'доход известен' END AS income_status,
    COUNT(*)                                          AS n_decisions,
    SUM(CASE WHEN action_taken = 3 THEN 1 ELSE 0 END) AS n_denied,
    AVG(CASE WHEN action_taken = 3 THEN 1.0 ELSE 0.0 END) AS denial_rate
FROM decisions
WHERE action_taken IN (1, 2, 3)
GROUP BY income_status
ORDER BY income_status;
