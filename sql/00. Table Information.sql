SELECT
	'users' AS table_name,
	COUNT(*) AS total_records
FROM users

UNION ALL

SELECT
	'events',
	COUNT(*)
FROM events

UNION ALL

SELECT
	'login_attempts',
	COUNT(*)
FROM login_attempts

UNION ALL

SELECT
	'kyc_records',
	COUNT(*)
FROM kyc_records

UNION ALL

SELECT
	'transactions',
	COUNT(*)
FROM transactions