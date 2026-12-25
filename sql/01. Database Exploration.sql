-- 0. Check user records
SELECT
	COUNT(*) AS total_user_records,
	COUNT(user_id) AS records_with_userID,
	COUNT(DISTINCT user_id) AS unique_users
FROM users;

-- 1. Check login records
SELECT
	COUNT(*) AS total_login_records,
	COUNT(user_id) AS records_with_userID,
	COUNT(DISTINCT user_id) AS unique_users
FROM login_attempts;

-- 2. Check unmatched login records
SELECT
	COUNT(*) AS unmatched_login_records
FROM login_attempts AS l
LEFT JOIN users AS u
	ON l.user_id = u.user_id
WHERE u.user_id IS NULL;

-- 3. Check evet records
SELECT
	COUNT(*) AS total_event_records,
	COUNT(user_id) AS records_with_userID,
	COUNT(DISTINCT user_id) AS user_id
FROM events;

-- 4. Check unmatched event records
SELECT
	COUNT(*) AS unmatched_event_records
FROM events AS e
LEFT JOIN users AS u
	ON e.user_id = u.user_id
WHERE u.user_id IS NULL;


-- 5. Check KYC records
SELECT
	COUNT(*) AS total_kyc_records,
	COUNT(user_id) AS records_with_userID,
	COUNT(DISTINCT user_id) AS unique_users
FROM kyc_records;

-- 6. Check unmatched kyc records
SELECT
	COUNT(*) AS unmatched_kyc_records
FROM kyc_records as k
LEFT JOIN users AS u
	ON k.user_id = u.user_id
WHERE u.user_id IS NULL;

-- 7. Check transaction records
SELECT
	COUNT(*) AS total_transaction_records,
	COUNT(user_id) AS records_with_userID,
	COUNT(DISTINCT user_id) AS unique_users
FROM transactions;

-- 8. Check unmatched transaction records
SELECT
	COUNT(*) AS unmatched_transaction_records
FROM transactions AS t
LEFT JOIN users AS u
	ON t.user_id = u.user_id
WHERE u.user_id IS NULL;


-- 9. Database Inspection
-- Identify column names; data types; PK; a table declared relationships/no
SELECT
	'users' AS table_name,
	name AS column_name,
	type AS data_type,
	pk AS primary_key
FROM pragma_table_info('users')

UNION ALL

SELECT 'events', name, type, pk
FROM pragma_table_info('events')

UNION ALL

SELECT 'login_attempts', name, type, pk
FROM pragma_table_info('login_attempts')

UNION ALL
SELECT 'kyc_records', name, type, pk
FROM pragma_table_info('kyc_records')

UNION ALL

SELECT 'transactions', name, type, pk
FROM pragma_table_info('transactions')

ORDER BY table_name, column_name;


-- 10. Users Table ID Validation
SELECT
	COUNT(*) AS total_users,
	COUNT(user_id) AS records_with_userID,
	COUNT(DISTINCT user_id) AS unique_userID,
	COUNT(*) - COUNT(user_id) AS null_userID
FROM users;


-- 11. Individual Record ID Validation
SELECT
	COUNT(*) AS total_records,
	COUNT(event_id) AS records_with_eventID,
	COUNT(DISTINCT event_id) AS unique_eventID,
	COUNT(*) - COUNT(event_id) AS null_eventID
FROM events;

-- 12. login_id Validation
SELECT
	COUNT(*) AS total_login,
	COUNT(login_id) AS records_with_loginID,
	COUNT(DISTINCT login_id) AS unique_loginID,
	COUNT(*) - COUNT(login_id) AS null_loginID
FROM login_attempts;


-- 13. KYC_ID Validation
SELECT
	COUNT(*) AS total_kycs,
	COUNT(kyc_id) AS records_with_kycID,
	COUNT(DISTINCT kyc_id) AS unique_kycID,
	COUNT(*) - COUNT(kyc_id) AS null_kycID
FROM kyc_records;

--14. transaction_id Validation
SELECT
	COUNT(*) AS total_trx,
	COUNT(transaction_id) AS records_with_trxID,
	COUNT(DISTINCT transaction_id) AS unique_trxID,
	COUNT(*) - COUNT(transaction_id) AS null_trxID
FROM transactions;


-- 15. Duplicate Events Checking
SELECT
	user_id,
	event_name,
	event_ts,
	COUNT(*) AS duplicate_count
FROM events
GROUP BY
	user_id,
	event_name,
	event_ts
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- 16. Total number of duplicate group calculations
SELECT
	COUNT(*) AS duplicate_groups,
	SUM(duplicate_count) AS duplicateGroups_records,
	SUM(duplicate_count - 1) AS excess_duplicate_records
FROM(
	SELECT	
		user_id,
		event_name,
		event_ts,
		COUNT(*) AS duplicate_count
	FROM events
	GROUP BY
		user_id,
		event_name,
		event_ts
	HAVING COUNT(*) > 1
);

-- 17. Identifying Event Types with Duplicates
SELECT
	event_name,
	COUNT(*) AS duplicate_groups,
	SUM(duplicate_count) AS total_records,
	SUM(duplicate_count - 1) AS excess_duplicates
FROM(
	SELECT
		user_id,
		event_name,
		event_ts,
		COUNT(*) AS duplicate_count
	FROM events
	GROUP BY
		user_id,
		event_name,
		event_ts
	HAVING COUNT(*) > 1
)
GROUP BY event_name
ORDER BY excess_duplicates DESC;


-- 18. Check Missing Values 
SELECT
	COUNT(*) AS total_events,
	
	SUM(CASE
			WHEN user_id IS NULL THEN 1
			ELSE 0
		END
	) AS missing_user_id,
	
	SUM(CASE
			WHEN event_name IS NULL THEN 1
			ELSE 0
		END
	) AS missing_event_name,
	
	SUM(CASE
			WHEN event_ts IS NULL THEN 1
			ELSE 0
		END
	) AS missing_event_ts,
	
	SUM(CASE
			WHEN platform IS NULL THEN 1
			ELSE 0
		END
	) AS missing_platform,
	
	SUM(CASE
			WHEN app_version IS NULL THEN 1
			ELSE 0
		END
	) AS missing_app_version

FROM events;


-- 19. Check missing values in login_attempts
SELECT
	COUNT(*) AS total_login_records,
	
	SUM(CASE
			WHEN user_id IS NULL THEN 1
			ELSE 0
		END
	) AS missing_user_id,
	
	SUM(CASE
			WHEN login_status IS NULL THEN 1
			ELSE 0
		END
	) AS missing_login_status,
	
	SUM(CASE
			WHEN login_ts IS NULL THEN 1
			ELSE 0
		END
	) AS missing_login_ts,
	
	SUM(CASE
			WHEN platform IS NULL THEN 1
			ELSE 0
		END
	) AS missing_platform,
	
	SUM(CASE
			WHEN app_version IS NULL THEN 1
			ELSE 0
		END
	) AS missing_appVersion,
	
	SUM(CASE
			WHEN error_code IS NULL THEN 1
			ELSE 0
		END
	) AS missing_error_code

FROM login_attempts;


-- 20. Checking error codes by login_status
SELECT
	login_status,
	COUNT(*) AS total_records,
	
	SUM(CASE
			WHEN error_code IS NULL THEN 1
			ELSE 0
		END
	) AS missing_error_code,
	
	SUM(CASE
			WHEN error_code IS NOT NULL THEN 1
			ELSE 0
		END
	) AS records_with_errorCode
FROM login_attempts
GROUP BY login_status


-- 21. KYC missing value validation
SELECT
	COUNT(*) AS total_kyc_records,
	SUM(CASE
			WHEN user_id IS NULL THEN 1
			ELSE 0
		END
	) AS missing_userID,
	SUM(CASE
			WHEN kyc_status IS NULL THEN 1
			ELSE 0
		END
	) AS missing_kyc_status,
	SUM(CASE
			WHEN kyc_started_ts IS NULL THEN 1
			ELSE 0
		END
	) AS missing_kyc_start_ts,
	SUM(CASE
			WHEN kyc_submitted_ts IS NULL THEN 1
			ELSE 0
		END
	) AS missing_kyc_submit_ts,
	SUM(CASE
			WHEN kyc_approved_ts IS NULL THEN 1
			ELSE 0
		END
	) AS missing_kyc_approved_ts
FROM kyc_records;


-- 22. Checking missing KYC timestamps
SELECT
	kyc_status,
	COUNT(*) AS total_records,
	SUM(CASE
			WHEN kyc_submitted_ts IS NULL THEN 1
			ELSE 0
		END
	) AS missing_submitted_ts,
	SUM(CASE
			WHEN kyc_approved_ts IS NULL THEN 1
			ELSE 0
		END
	) AS missing_approved_ts
FROM kyc_records
GROUP BY kyc_status
ORDER BY total_records DESC;


-- 23. Transactions missing value validation
SELECT
	COUNT(*) AS total_trx,
	SUM(CASE
			WHEN user_id IS NULL THEN 1
			ELSE 0
		END
	) AS missing_userID,
	SUM(CASE
			WHEN transaction_status IS NULL THEN 1
			ELSE 0
		END
	) AS missing_trx_status,
	SUM(CASE
			WHEN transaction_ts IS NULL THEN 1
			ELSE 0
		END
	) AS missing_trx_ts,
	SUM(CASE
			WHEN transaction_type IS NULL THEN 1
			ELSE 0
		END
	) AS missing_trx_type,
	SUM(CASE
			WHEN amount IS NULL THEN 1
			ELSE 0
		END
	) AS missing_amount,
	SUM(CASE 
			WHEN currency IS NULL THEN 1
			ELSE 0
		END
	) AS missing_currency,
	SUM(CASE
			WHEN payment_method IS NULL THEN 1
			ELSE 0
		END
	) AS missing_payment_method,
	SUM(CASE
			WHEN risk_flag IS NULL THEN 1
			ELSE 0
		END
	) AS missing_risk_flag
FROM transactions;


-- 24. Users missing value validation
SELECT 
	COUNT(*) AS total_users,
	SUM(CASE
			WHEN user_id IS NULL THEN 1
			ELSE 0
		END
	) AS missing_userID,
	SUM(CASE
			WHEN registration_ts IS NULL THEN 1
			ELSE 0
		END
	) AS missing_reg_ts,
	SUM(CASE
			WHEN platform IS NULL THEN 1
			ELSE 0
		END
	) AS missing_platform,
	SUM(CASE
			WHEN acquisition_channel IS NULL THEN 1
			ELSE 0
		END
	) AS missing_acq_chann,
	SUM(CASE
			WHEN city IS NULL THEN 1
			ELSE 0
		END
	) AS missing_city,
	SUM(CASE
			WHEN initial_app_version IS NULL THEN 1
			ELSE 0
		END
	) AS missing_init_appVers,
	SUM(CASE
			WHEN device_type IS NULL THEN 1
			ELSE 0
		END
	) AS missing_deviceType
FROM users;


-- 25. Categorical values in users validation
SELECT
	'platform' AS column_name,
	platform AS category
FROM (
	SELECT DISTINCT platform 
	FROM users)

UNION ALL

SELECT 
	'initial_app_version',
	initial_app_version
FROM(
	SELECT DISTINCT initial_app_version
	FROM users)

UNION ALL

SELECT
	'device_type',
	device_type
FROM(
	SELECT DISTINCT device_type
	FROM users)

UNION ALL

SELECT	
	'acquisition_channel',
	acquisition_channel
FROM(
	SELECT DISTINCT acquisition_channel
	FROM users)

ORDER BY
	column_name DESC,
	category;


	
-- 26. Categorical values in transactions validation
SELECT
    'transaction_status' AS column_name,
    transaction_status AS category
FROM (
    SELECT DISTINCT transaction_status
    FROM transactions
)

UNION ALL

SELECT
	'transaction_type',
	transaction_type
FROM(
	SELECT DISTINCT transaction_type
	FROM transactions
)

UNION ALL

SELECT
	'currency',
	currency
FROM(
	SELECT DISTINCT currency
	FROM transactions
)

UNION ALL

SELECT
	'payment_method',
	payment_method
FROM(
	SELECT DISTINCT payment_method
	FROM transactions
)


UNION ALL

SELECT
	'risk_flag',
	risk_flag
FROM(
	SELECT DISTINCT risk_flag
	FROM transactions
)
ORDER BY
	column_name DESC,
	category;
	

-- 27. Categorical value in events validation
SELECT
	'event_name' AS column_name,
	event_name AS category
FROM(
	SELECT DISTINCT event_name
	FROM events
)

UNION ALL

SELECT
	'platform',
	platform
FROM(
	SELECT DISTINCT platform
	FROM events
)

UNION ALL

SELECT
	'app_version',
	app_version
FROM(
	SELECT DISTINCT app_version
	FROM events
)

UNION ALL
	
SELECT
	'error_code',
	error_code
FROM(
	SELECT DISTINCT error_code
	FROM events
)

UNION ALL

SELECT
	'auth_method',
	auth_method
FROM(
	SELECT DISTINCT auth_method
	FROM events
)

UNION ALL

SELECT
	'source',
	source
FROM(
	SELECT DISTINCT source
	FROM events
)

ORDER BY
	column_name DESC,
	category
;


-- 28. Categorical values in login_attempts Validation
SELECT
    'login_status' AS column_name,
    login_status AS category
FROM (
    SELECT DISTINCT login_status
    FROM login_attempts
)

UNION ALL

SELECT
    'platform',
    platform
FROM (
    SELECT DISTINCT platform
    FROM login_attempts
)

UNION ALL

SELECT
    'app_version',
    app_version
FROM (
    SELECT DISTINCT app_version
    FROM login_attempts
)

UNION ALL

SELECT
    'auth_method',
    auth_method
FROM (
    SELECT DISTINCT auth_method
    FROM login_attempts
)

UNION ALL

SELECT
    'error_code',
    error_code
FROM (
    SELECT DISTINCT error_code
    FROM login_attempts
)

ORDER BY 
	column_name, 
	category
;


-- 29. Categorical values in kyc_records Validation
SELECT
	'kyc_status' AS column_name,
	kyc_status AS category
FROM(
	SELECT DISTINCT kyc_status
	FROM kyc_records
)
ORDER BY category;



-- 30. Numerical data in transactions table validation
SELECT
	COUNT(*) AS total_transactions,
	MIN(amount) AS minimum_amount,
	MAX(amount) AS maximum_amount,
	ROUND(AVG(amount), 2) AS avg_amount,
	SUM(amount) AS total_amount,
	SUM(CASE
			WHEN amount = 0 THEN 1
			ELSE 0
		END
	) AS zero_amount,
	SUM(CASE
			WHEN amount < 0 THEN 1
			ELSE 0
		END
	) AS negative_amount
FROM transactions;


-- 31. events.amount_idr in events table validation
SELECT
    COUNT(*) AS total_events,
    COUNT(amount_idr) AS records_with_amount,
    MIN(amount_idr) AS minimum_amount,
    MAX(amount_idr) AS maximum_amount,
    ROUND(AVG(amount_idr), 2) AS average_amount,
    SUM(amount_idr) AS total_amount,
    SUM(CASE
        WHEN amount_idr = 0 THEN 1
        ELSE 0
    END) AS zero_amount_records,
    SUM(CASE
        WHEN amount_idr < 0 THEN 1
        ELSE 0
    END) AS negative_amount_records
FROM events;


-- 32. Identifying which events contain amounts
SELECT
	event_name,
	COUNT(*) AS total_events,
	COUNT(amount_idr) AS events_with_amount,
	SUM(CASE
			WHEN amount_idr IS NULL THEN 1
			ELSE 0
		END
	) AS events_without_amount,
	ROUND(AVG(amount_idr), 2) AS avg_amount
FROM events
GROUP BY event_name
ORDER BY events_with_amount DESC;


-- 33. Date & timestamp validation
SELECT
	'users.registration_ts' AS ts_column,
	MIN(registration_ts) AS earliers_ts,
	MAX(registration_ts) AS latest_ts
FROM users

UNION ALL

SELECT
	'events.event_ts',
	MIN(event_ts),
	MAX(event_ts)
FROM events

UNION ALL

SELECT	
	'login_attempts.login_ts',
	MIN(login_ts),
	MAX(login_ts)
FROM login_attempts

UNION ALL

SELECT
	'kyc_records.kyc_started_ts',
	MIN(kyc_started_ts),
	MAX(kyc_started_ts)
FROM kyc_records

UNION ALL

SELECT
	'kyc_records.kyc_submitted_ts',
	MIN(kyc_submitted_ts),
	MAX(kyc_submitted_ts)
FROM kyc_records

UNION ALL

SELECT
	'kyc_records.kyc_approved_ts',
	MIN(kyc_approved_ts),
	MAX(kyc_approved_ts)
FROM kyc_records

UNION ALL

SELECT
	'transactions.transaction_ts',
	MIN(transaction_ts),
	MAX(transaction_ts)
FROM transactions;


-- 34. Check future dates
SELECT
    'users.registration_ts' AS timestamp_column,
    COUNT(*) AS future_records
FROM users
WHERE registration_ts > '2026-12-09 23:59:59'

UNION ALL

SELECT
    'events.event_ts',
    COUNT(*)
FROM events
WHERE event_ts > '2026-12-09 23:59:59'

UNION ALL

SELECT
    'login_attempts.login_ts',
    COUNT(*)
FROM login_attempts
WHERE login_ts > '2026-12-09 23:59:59'

UNION ALL

SELECT
    'kyc_records.kyc_started_ts',
    COUNT(*)
FROM kyc_records
WHERE kyc_started_ts > '2026-12-09 23:59:59'

UNION ALL

SELECT
    'kyc_records.kyc_submitted_ts',
    COUNT(*)
FROM kyc_records
WHERE kyc_submitted_ts > '2026-12-09 23:59:59'

UNION ALL

SELECT
    'kyc_records.kyc_approved_ts',
    COUNT(*)
FROM kyc_records
WHERE kyc_approved_ts > '2026-12-09 23:59:59'

UNION ALL

SELECT
    'transactions.transaction_ts',
    COUNT(*)
FROM transactions
WHERE transaction_ts > '2026-12-09 23:59:59';


-- 35. Checking transactions date timestapms
SELECT
	transaction_id,
	transaction_ts
FROM transactions
WHERE transaction_ts > '2026-12-09 23:59:59'
ORDER BY transaction_ts DESC;


-- Continuing to verify
SELECT
	COUNT(*) AS future_trx_records
FROM transactions
WHERE transaction_ts > '2026-12-09 23:59:59';


-- 36. KYC ts sequence Validation
SELECT
	kyc_id,
	user_id,
	kyc_status,
	kyc_started_ts,
	kyc_submitted_ts, 
	kyc_approved_ts
FROM kyc_records
WHERE
	(
		kyc_submitted_ts IS NOT NULL
		AND kyc_submitted_ts < kyc_started_ts
	)
	OR
	(
		kyc_approved_ts IS NOT NULL
		AND kyc_submitted_ts IS NOT NULL
		AND kyc_approved_ts < kyc_submitted_ts
	)
	OR
	(
		kyc_approved_ts IS NOT NULL
		AND kyc_approved_ts < kyc_started_ts
	);
	