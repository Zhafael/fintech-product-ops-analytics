-- 1. End-to-end user journey analysis

WITH registration_started AS(
	SELECT
		user_id,
		MIN(event_ts) AS first_started_ts
	FROM events
	WHERE event_name = 'registration_started'
	GROUP BY user_id
),

registration_completed AS (
    SELECT
        r.user_id,
        MIN(e.event_ts) AS first_completed_ts
    FROM registration_started AS r
    INNER JOIN events AS e
        ON r.user_id = e.user_id
        AND e.event_name = 'registration_completed'
        AND e.event_ts >= r.first_started_ts
    GROUP BY r.user_id
),

kyc_progress AS (
    SELECT
        k.user_id,
        k.kyc_started_ts,

        CASE
            WHEN k.kyc_submitted_ts >= k.kyc_started_ts
            THEN k.kyc_submitted_ts
        END AS valid_submitted_ts,

        CASE
            WHEN k.kyc_submitted_ts >= k.kyc_started_ts
            AND k.kyc_approved_ts >= k.kyc_submitted_ts
            THEN k.kyc_approved_ts
        END AS valid_approved_ts

    FROM kyc_records AS k
    INNER JOIN registration_completed AS r
        ON k.user_id = r.user_id
        AND k.kyc_started_ts >= r.first_completed_ts
),

activation AS (
    SELECT
        k.user_id,

        MIN(t.transaction_ts) AS first_success_trx_ts,

        MIN(CASE
            WHEN t.transaction_type = 'Deposit'
            THEN t.transaction_ts
        END) AS first_success_deposit_ts

    FROM kyc_progress AS k
    INNER JOIN transactions AS t
        ON k.user_id = t.user_id
        AND t.transaction_status = 'Success'
        AND t.transaction_ts >= k.valid_approved_ts

    GROUP BY k.user_id
)

SELECT
    COUNT(DISTINCT s.user_id)
        AS registration_started,

    COUNT(DISTINCT r.user_id)
        AS registration_completed,

    COUNT(DISTINCT k.user_id)
        AS kyc_started,

    COUNT(DISTINCT CASE
        WHEN k.valid_submitted_ts IS NOT NULL
        THEN k.user_id
    END) AS kyc_submitted,

    COUNT(DISTINCT CASE
        WHEN k.valid_approved_ts IS NOT NULL
        THEN k.user_id
    END) AS kyc_approved,

    COUNT(DISTINCT a.user_id)
        AS successful_trx_users,

    COUNT(DISTINCT CASE
        WHEN a.first_success_deposit_ts IS NOT NULL
        THEN a.user_id
    END) AS successful_deposit_users

FROM registration_started AS s

LEFT JOIN registration_completed AS r
    ON s.user_id = r.user_id

LEFT JOIN kyc_progress AS k
    ON s.user_id = k.user_id

LEFT JOIN activation AS a
    ON s.user_id = a.user_id;


-- 2. KPI consolidation
WITH registration_started AS(
	SELECT
		user_id,
		MIN(event_ts) AS first_started_ts
	FROM events
	WHERE event_name = 'registration_started'
	GROUP BY user_id
),

registration_completed AS (
    SELECT
        r.user_id,
        MIN(e.event_ts) AS first_completed_ts
    FROM registration_started AS r
    INNER JOIN events AS e
        ON r.user_id = e.user_id
        AND e.event_name = 'registration_completed'
        AND e.event_ts >= r.first_started_ts
    GROUP BY r.user_id
),

kyc_progress AS (
    SELECT
        k.user_id,
        k.kyc_started_ts,

        CASE
            WHEN k.kyc_submitted_ts >= k.kyc_started_ts
            THEN k.kyc_submitted_ts
        END AS valid_submitted_ts,

        CASE
            WHEN k.kyc_submitted_ts >= k.kyc_started_ts
            AND k.kyc_approved_ts >= k.kyc_submitted_ts
            THEN k.kyc_approved_ts
        END AS valid_approved_ts

    FROM kyc_records AS k
    INNER JOIN registration_completed AS r
        ON k.user_id = r.user_id
        AND k.kyc_started_ts >= r.first_completed_ts
),

activation AS (
    SELECT
        k.user_id,

        MIN(t.transaction_ts) AS first_success_trx_ts,

        MIN(CASE
            WHEN t.transaction_type = 'Deposit'
            THEN t.transaction_ts
        END) AS first_success_deposit_ts

    FROM kyc_progress AS k
    INNER JOIN transactions AS t
        ON k.user_id = t.user_id
        AND t.transaction_status = 'Success'
        AND t.transaction_ts >= k.valid_approved_ts

    GROUP BY k.user_id
)

,
user_funnel AS (
    SELECT
        COUNT(DISTINCT s.user_id)
            AS registration_started,

        COUNT(DISTINCT r.user_id)
            AS registration_completed,

        COUNT(DISTINCT k.user_id)
            AS kyc_started,

        COUNT(DISTINCT CASE
            WHEN k.valid_approved_ts IS NOT NULL
            THEN k.user_id
        END) AS kyc_approved,

        COUNT(DISTINCT a.user_id)
            AS successful_trx_users,

        COUNT(DISTINCT CASE
            WHEN a.first_success_deposit_ts IS NOT NULL
            THEN a.user_id
        END) AS successful_deposit_users

    FROM registration_started AS s

    LEFT JOIN registration_completed AS r
        ON s.user_id = r.user_id

    LEFT JOIN kyc_progress AS k
        ON s.user_id = k.user_id

    LEFT JOIN activation AS a
        ON s.user_id = a.user_id
),

login_kpis AS (
    SELECT
        COUNT(*) AS total_login_attempts,

        ROUND(
            100.0 * SUM(CASE
                WHEN login_status = 'Success' THEN 1
                ELSE 0
            END) / COUNT(*),
            2
        ) AS login_success_rate

    FROM login_attempts
),

transaction_kpis AS (
    SELECT
        COUNT(*) AS total_transactions,

        ROUND(
            100.0 * SUM(CASE
                WHEN transaction_status = 'Success' THEN 1
                ELSE 0
            END) / COUNT(*),
            2
        ) AS transaction_success_rate,

        SUM(amount) AS total_transaction_value,

        SUM(CASE
            WHEN transaction_status = 'Success'
            THEN amount
            ELSE 0
        END) AS successful_transaction_value

    FROM transactions
)

SELECT
    f.registration_started AS total_users,

    ROUND(
        100.0 * f.registration_completed
        / f.registration_started, 2
    ) AS registration_completion_rate,

    ROUND(
        100.0 * f.kyc_approved
        / f.kyc_started, 2
    ) AS kyc_completion_rate,

    ROUND(
        100.0 * f.successful_trx_users
        / f.kyc_approved, 2
    ) AS activation_rate,

    ROUND(
        100.0 * f.successful_deposit_users
        / f.kyc_approved, 2
    ) AS deposit_conversion_rate,

    ROUND(
        100.0 * f.successful_trx_users
        / f.registration_started, 2
    ) AS end_to_end_conversion_rate,

    l.total_login_attempts,
    l.login_success_rate,

    t.total_transactions,
    t.transaction_success_rate,
    t.total_transaction_value,
    t.successful_transaction_value

FROM user_funnel AS f

CROSS JOIN login_kpis AS l

CROSS JOIN transaction_kpis AS t;



-- 3. 