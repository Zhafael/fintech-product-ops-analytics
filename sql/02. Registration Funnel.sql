-- 1. Identifying registration event oounts
SELECT
    event_name,
    COUNT(*) AS total_events,
    COUNT(DISTINCT user_id) AS unique_users
FROM events
WHERE event_name IN (
    'registration_started',
    'registration_completed'
)
GROUP BY event_name
ORDER BY event_name DESC;


-- 2. Identifying users who started but didnt complete
SELECT
	COUNT(DISTINCT start.user_id) AS users_started_not_completed
FROM events AS start
LEFT JOIN events AS completed
	ON start.user_id = completed.user_id
	AND completed.event_name = 'registration_completed'
WHERE start.event_name = 'registration_started'
	AND completed.user_id IS NULL;

	
-- 3. Identifying repeated registration events
SELECT
	event_name,
	user_id,
	COUNT(*) AS event_count
FROM events
WHERE event_name IN(
	'registration_started',
	'registration_completed'
)
GROUP BY
	event_name,
	user_id
HAVING COUNT(*) > 1
ORDER BY event_count DESC;


-- 4. Identifying users who completed without starting
SELECT
	COUNT(DISTINCT completed.user_id) AS completed_without_start
FROM events AS completed
LEFT JOIN events AS started
	ON completed.user_id = started.user_id
	AND started.event_name = 'registration_started'
WHERE completed.event_name = 'registration_completed'
	AND started.user_id IS NULL;


-- 5. Identifying registration drop-off by platform
SELECT
	u.platform,
	COUNT(DISTINCT CASE
			WHEN e.event_name = 'registration_started'
			THEN e.user_id
		END
	) AS users_started,
	COUNT(DISTINCT CASE
			WHEN e.event_name = 'registration_completed'
			THEN e.user_id
		END
	) AS users_completed,
	COUNT(DISTINCT CASE
			WHEN e.event_name = 'registration_started'
			THEN e.user_id
		END
	)
	-
	COUNT(DISTINCT CASE
			WHEN e.event_name = 'registration_completed'
			THEN e.user_id
		END
	) AS users_droppedOff,
	ROUND(
		100.0*COUNT(DISTINCT CASE
				WHEN e.event_name = 'registration_completed'
				THEN e.user_id
			END
	)
	/
	COUNT(DISTINCT CASE
			WHEN e.event_name = 'registration_started'
			THEN e.user_id
		END
		),2
	) AS completed_rate
FROM users AS u
LEFT JOIN events AS e
	ON u.user_id = e.user_id
	AND e.event_name IN(
		'registration_started',
		'registration_completed'
		)
GROUP BY u.platform
ORDER BY completed_rate DESC;


-- 6. Registration completion by acquisition channel
SELECT
	u.acquisition_channel,
	COUNT(DISTINCT CASE
			WHEN e.event_name = 'registration_started'
			THEN e.user_id
		END
	) AS acq_started,
	COUNT(DISTINCT CASE
			WHEN e.event_name = 'registration_completed'
			THEN e.user_id
		END
	) AS acq_completed,
	COUNT(DISTINCT CASE
			WHEN e.event_name = 'registration_started'
			THEN e.user_id
		END
	)
	-
	COUNT(DISTINCT CASE
			WHEN e.event_name = 'registration_completed'
			THEN e.user_id
		END
	) AS acq_droppedOff,
	ROUND(
		100.0 * COUNT(DISTINCT CASE
							WHEN e.event_name = 'registration_completed'
							THEN e.user_id
						END
				)
				/
				COUNT(DISTINCT CASE
							WHEN e.event_name = 'registration_started'
							THEN e.user_id
						END
					), 2
	) AS completion_rate
FROM users AS u
LEFT JOIN events AS e
	ON u.user_id = e.user_id
	AND e.event_name IN(
		'registration_started',
		'registration_completed'
	)
GROUP BY u.acquisition_channel
ORDER BY completion_rate DESC;


-- 7. Registration completion by time sequence
WITH registration_timeline AS(
	SELECT
		user_id,
		MIN(CASE
				WHEN event_name = 'registration_started'
				THEN event_ts
			END) AS first_start,
		MIN(CASE
				WHEN event_name = 'registration_completed'
				THEN event_ts
			END) AS first_completed
	FROM events
	WHERE event_name IN(
		'registration_started',
		'registration_completed'
	)
	GROUP BY user_id
)

SELECT
	user_id,
	first_start,
	first_completed
FROM registration_timeline
WHERE first_completed < first_start;


-- Login performance analysis -- 

-- 8. Overall login performance
SELECT
	COUNT(*) AS total_attempts,
	COUNT(DISTINCT user_id) AS unique_users,
	SUM(CASE
			WHEN login_status = 'Success' THEN 1
			ELSE 0
		END
	) AS success_attempts,
	SUM(CASE
			WHEN login_status = 'Failed' THEN 1
			ELSE 0
		END
	) AS failed_attempts,
	ROUND(
		100.0 * SUM(CASE
			WHEN login_status = 'Success' THEN 1
			ELSE 0
		END) / COUNT(*), 2
	) AS success_rate,
	ROUND(
		100.0 * SUM(CASE
			WHEN login_status ='Failed' THEN 1
			ELSE 0
		END) / COUNT(*), 2
	) AS fail_rate
FROM login_attempts;


-- 9. Login performance by platform
SELECT
	platform,
	COUNT(*) AS total_attempts,
	SUM(CASE
			WHEN login_status = 'Success' THEN 1
			ELSE 0
		END
	) AS success_attempts,
	SUM(CASE
			WHEN login_status = 'Failed' THEN 1
			ELSE 0
		END
	) AS failed_attempts,
	ROUND(
		100.0 * SUM(CASE
			WHEN login_status = 'Success' THEN 1
			ELSE 0
		END) / COUNT(*), 2
	) AS success_rate,
	ROUND(
		100.0 * SUM(CASE
			WHEN login_status = 'Failed' THEN 1
			ELSE 0
		END) / COUNT(*), 2
	) AS fail_rate
FROM login_attempts
GROUP BY platform
ORDER BY
	success_rate DESC,
	fail_rate DESC;

	
-- 10. Login error code
SELECT
	error_code,
	COUNT(*) AS total_failure,
	COUNT(DISTINCT user_id) AS affected_users
FROM login_attempts
WHERE login_status = 'Failed'
GROUP BY error_code
ORDER BY total_failure DESC;


-- 11. Login performance by auth method
SELECT
	auth_method,
	COUNT(*) AS total_attempts,
	SUM(CASE
			WHEN login_status = 'Success' THEN 1
			ELSE 0
		END
	) AS success_attempts,
	SUM(CASE
			WHEN login_status = 'Failed' THEN 1
			ELSE 0
		END
	) AS failed_attempts,
	ROUND(
		100.0 * SUM(CASE
			WHEN login_status = 'Success' THEN 1
			ELSE 0
		END
	) / COUNT(*),
	2
	) AS success_rate,
	ROUND(
		100.0 * SUM(CASE
			WHEN login_status = 'Failed' THEN 1
			ELSE 0
		END
	) / COUNT(*),
	2
	) AS failed_rate
FROM login_attempts
GROUP BY auth_method
ORDER BY
	success_rate DESC,
	failed_rate DESC;
	

-- 12. Error codes by auth method
SELECT
	auth_method,
	error_code,
	COUNT(*) AS total_failures,
	COUNT(DISTINCT user_id) AS affected_users
FROM login_attempts
WHERE login_status = 'Failed'
GROUP BY
	auth_method,
	error_code
ORDER BY
	auth_method,
	total_failures DESC;


-- 13. Analyzing login failures overtime
SELECT
	STRFTIME('%Y-%m', login_ts) AS login_month,
	COUNT(*) AS total_attempts,
	SUM(CASE
			WHEN login_status = 'Failed' THEN 1
			ELSE 0
		END
	) AS failed_attempts,
	ROUND(
		100.0 * SUM(CASE
			WHEN login_status = 'Failed' THEN 1
			ELSE 0
		END) / COUNT(*),
		2
	) AS failed_rate
FROM login_attempts
GROUP BY strftime('%Y-%m', login_ts)
ORDER BY login_month;


-- 14. Investigation of why May failure is higher by platform
SELECT
    STRFTIME('%Y-%m', login_ts) AS login_month,
    platform,
    COUNT(*) AS total_attempts,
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
    STRFTIME('%Y-%m', login_ts),
    platform
ORDER BY
    login_month,
    platform;
	

-- 15. Investigation login failures by app version on May
SELECT
	platform,
	app_version,
	COUNT(*) AS total_attempts,
	SUM(CASE
			WHEN login_status = 'Failed' THEN 1
			ELSE 0
		END
	) AS failed_attempts,
	ROUND(
		100.0 * SUM(CASE
			WHEN login_status	 = 'Failed' THEN 1
			ELSE 0
		END) / COUNT(*),
		2
	) AS failure_rate
FROM login_attempts
WHERE STRFTIME('%Y-%m', login_ts) = '2026-05'
GROUP BY
	platform,
	app_version
ORDER BY
	platform,
	failure_rate DESC;
	

-- 16. Android app version 6.0.0 performance per months
SELECT
    STRFTIME('%Y-%m', login_ts) AS login_month,
    app_version,
    COUNT(*) AS total_attempts,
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
WHERE platform = 'Android'
    AND app_version = '6.0.0'
GROUP BY
    STRFTIME('%Y-%m', login_ts),
    app_version
ORDER BY login_month;


-- 17. Identifying the errors on May in Android 6.0.0
SELECT
    error_code,
    COUNT(*) AS total_failures,
    COUNT(DISTINCT user_id) AS affected_users
FROM login_attempts
WHERE platform = 'Android'
    AND app_version = '6.0.0'
    AND STRFTIME('%Y-%m', login_ts) = '2026-05'
    AND login_status = 'Failed'
GROUP BY error_code
ORDER BY total_failures DESC;


-- 18. May erorrs with June errors comparison
SELECT
    error_code,
    COUNT(*) AS total_failures,
    COUNT(DISTINCT user_id) AS affected_users
FROM login_attempts
WHERE platform = 'Android'
    AND app_version = '6.0.0'
    AND STRFTIME('%Y-%m', login_ts) = '2026-06'
    AND login_status = 'Failed'
GROUP BY error_code
ORDER BY total_failures DESC;


-- 19. Login failure trend by error code
SELECT
    STRFTIME('%Y-%m', login_ts) AS login_month,
    error_code,
    COUNT(*) AS total_failures,
    COUNT(DISTINCT user_id) AS affected_users
FROM login_attempts
WHERE login_status = 'Failed'
GROUP BY
    STRFTIME('%Y-%m', login_ts),
    error_code
ORDER BY
    login_month,
    total_failures DESC;