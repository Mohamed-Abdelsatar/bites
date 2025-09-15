/* acquired users in February 2025 */
SELECT COUNT(DISTINCT user_id) AS acquired_users
FROM `bites-472123.bites_fellowship.subscriptions`
WHERE EXTRACT(YEAR FROM start_date) = 2025
AND EXTRACT(MONTH FROM start_date) = 2;

/* converted users in April 2025 */
WITH first_paid AS (
  SELECT user_id, MIN(start_date) AS first_paid_date
  FROM `bites-472123.bites_fellowship.subscriptions`
  WHERE type_id > 1
  GROUP BY user_id
)
SELECT COUNT(DISTINCT f.user_id) AS converted_in_apr_2025
FROM first_paid f
JOIN `bites-472123.bites_fellowship.subscriptions` s
  ON s.user_id = f.user_id
WHERE s.type_id = 1
  AND s.start_date < f.first_paid_date
  AND EXTRACT(YEAR FROM f.first_paid_date)=2025
  AND EXTRACT(MONTH FROM f.first_paid_date)=4;

/* upgraded users in April 2025 */
WITH ordered AS (
  SELECT
    user_id,
    start_date,
    type_id,
    LAG(type_id) OVER (PARTITION BY user_id ORDER BY start_date) AS prev_type
  FROM `bites-472123.bites_fellowship.subscriptions`
)
SELECT COUNT(DISTINCT user_id) AS upgraded_in_apr_2025
FROM ordered
WHERE prev_type IS NOT NULL
  AND type_id > prev_type
  AND EXTRACT(YEAR FROM start_date)=2025
  AND EXTRACT(MONTH FROM start_date)=4;

/* downgraded users in April 2025 */
WITH ordered AS (
  SELECT
    user_id,
    start_date,
    type_id,
    LAG(type_id) OVER (PARTITION BY user_id ORDER BY start_date) AS prev_type
  FROM `bites-472123.bites_fellowship.subscriptions`
)
SELECT COUNT(DISTINCT user_id) AS upgraded_in_apr_2025
FROM ordered
WHERE prev_type IS NOT NULL
  AND type_id < prev_type
  AND EXTRACT(YEAR FROM start_date)=2025
  AND EXTRACT(MONTH FROM start_date)=4;

/* Churned users in August 2025 */
WITH last_sub AS (
  SELECT
    user_id,
    MAX(start_date) AS last_start
  FROM `bites-472123.bites_fellowship.subscriptions`
  GROUP BY user_id
)
SELECT COUNT(DISTINCT s.user_id) AS churned_in_august_2025
FROM last_sub l
JOIN `bites-472123.bites_fellowship.subscriptions` s
  ON s.user_id = l.user_id AND s.start_date = l.last_start
WHERE EXTRACT(YEAR FROM s.expiry_date) = 2025
  AND EXTRACT(MONTH FROM s.expiry_date) = 8;