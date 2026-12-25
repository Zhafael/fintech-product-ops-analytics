-- 1. Overall login performance by app version
SELECT
    app_version,
    COUNT(*) AS total_attempts,
    SUM(CASE
        WHEN login_status = 'Success' THEN 1
        ELSE 0
    END) AS successful_attempts,
    SUM(CASE
        WHEN login_status = 'Failed' THEN 1
        ELSE 0
    END) AS failed_attempts,
    ROUND(
        100.0 * SUM(CASE
            WHEN login_status = 'Success' THEN 1
            ELSE 0
        END) / COUNT(*),
        2
    ) AS success_rate,
    ROUND(
        100.0 * SUM(CASE
            WHEN login_status = 'Failed' THEN 1
            ELSE 0
        END) / COUNT(*),
        2
    ) AS failure_rate
FROM login_attempts
GROUP BY app_version
ORDER BY failure_rate DESC;


-- 2. App version by platform comparison
SELECT
    platform,
    app_version,
    COUNT(*) AS total_attempts,
    SUM(CASE
        WHEN login_status = 'Success' THEN 1
        ELSE 0
    END) AS successful_attempts,
    SUM(CASE
        WHEN login_status = 'Failed' THEN 1
        ELSE 0
    END) AS failed_attempts,
    ROUND(
        100.0 * SUM(CASE
            WHEN login_status = 'Failed' THEN 1
            ELSE 0
        END) / COUNT(*),
        2
    ) AS failure_rate
FROM login_attempts
GROUP BY
    platform,
    app_version
ORDER BY
    platform,
    failure_rate DESC;
	

-- 3. App version usage distribution
SELECT
	platform,
	app_version,
	COUNT(*) AS total_attempts,
	COUNT(DISTINCT user_id) AS unique_users,
	ROUND(
		100.0*COUNT(*)/
		SUM(COUNT(*)) OVER (PARTITION BY platform),
		2
	) AS usage_share
FROM login_attempts
GROUP BY
	platform,
	app_version
ORDER BY
	platform,
	usage_share DESC;
	
	
-- 4. Monthly app version performance
SELECT
    STRFTIME('%Y-%m', login_ts) AS login_month,
    platform,
    app_version,
    COUNT(*) AS total_attempts,
    SUM(
        CASE
            WHEN login_status = 'Failed' THEN 1
            ELSE 0
        END
    ) AS failed_attempts,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN login_status = 'Failed' THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS failure_rate
FROM login_attempts
GROUP BY
    STRFTIME('%Y-%m', login_ts),
    platform,
    app_version
ORDER BY
    login_month,
    platform,
    app_version;
	

-- 5. App version performance by device type
SELECT
	u.platform,
	u.device_type,
	l.app_version,
	COUNT(*) AS total_attempts,
	SUM(CASE
		WHEN l.login_status = 'Failed' THEN 1
		ELSE 0
	END
	) AS failed_attempts,
	
	ROUND(
		100.0 * SUM(CASE
			WHEN login_status = 'Failed' THEN 1
			ELSE 0
		END
	) / COUNT(*), 2
	) AS failure_rate
FROM login_attempts AS l
INNER JOIN users AS u
	ON l.user_id = u.user_id
GROUP BY
	u.platform,
	u.device_type,
	l.app_version
ORDER BY
	u.platform,
	u.device_type,
	failure_rate DESC;

-- 6. Device type analysis during May anomaly
SELECT
	strftime('%Y-%m', l.login_ts) AS login_month,
	l.platform,
	u.device_type,
	l.app_version,
	COUNT(*) AS total_attempts,
	SUM(CASE
		WHEN l.login_status = 'Failed' THEN 1
		ELSE 0
	END
	) AS failed_attempts,
	ROUND(
		100.0 * SUM(CASE
			WHEN l.login_status = 'Failed' THEN 1
			ELSE 0
		END) / COUNT(*), 2
		) AS failure_rate
FROM login_attempts as l
INNER JOIN users AS u
	ON l.user_id = u.user_id
WHERE 
	l.platform = 'Android'
	AND l.app_version = '6.0.0'
GROUP BY
	strftime('%Y-%m', l.login_ts),
	l.platform,
	u.device_type,
	l.app_version
ORDER BY
	login_month,
	failure_rate DESC;