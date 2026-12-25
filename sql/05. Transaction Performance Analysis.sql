SELECT *
FROM transactions;

-- 1. Overall transactions performance
SELECT
	COUNT(*) AS total_transactions,
	
	COUNT(DISTINCT user_id) AS unique_users,
	
	SUM(CASE
			WHEN transaction_status = 'Success' THEN 1
			ELSE 0
		END
	) AS total_successful_attempts,
	
	SUM(CASE
			WHEN transaction_status = 'Failed' THEN 1
			ELSE 0
		END
	) AS total_failure_attempts,
	
	SUM(CASE
			WHEN transaction_status = 'Pending' THEN 1
			ELSE 0
		END
	) AS total_pending_attempts,
	
	ROUND(
		100.0 * SUM(CASE
			WHEN transaction_status = 'Success' THEN 1
			ELSE 0
		END) / COUNT(*), 2
	) AS success_rate,
	
	ROUND(
		100.0 * SUM(CASE 
			WHEN transaction_status = 'Failed' THEN 1
			ELSE 0
		END) / COUNT(*), 2
	) AS failure_rate,
	
	ROUND(
		100.0 * SUM(CASE
			WHEN transaction_status = 'Pending' THEN 1
			ELSE 0
		END) / COUNT(*), 2
	) AS pending_rate

FROM transactions;



-- 2. Withdrawal vs. Deposit transaction performance
SELECT DISTINCT
	transaction_type
FROM transactions;

SELECT
	transaction_type AS tType,
	
	COUNT(*) AS total_transactions,
	
	COUNT(DISTINCT user_id) AS unique_users,
	
	SUM(CASE
			WHEN transaction_status = 'Success' THEN 1
			ELSE 0
		END
	) AS total_successful_trx,
	
	SUM(CASE
			WHEN transaction_status = 'Failed' THEN 1
			ELSE 0
		END
	) AS total_failure_trx,
	
	SUM(CASE
			WHEN transaction_status = 'Pending' THEN 1
			ELSE 0 
		END
	) AS total_pending_trx,
	
	ROUND(
		100.0 * SUM(CASE
			WHEN transaction_status = 'Success' THEN 1
			ELSE 0
		END) / COUNT(*),
	2) AS success_rate,
	
	ROUND(
		100.0 * SUM(CASE
			WHEN transaction_status = 'Failed' THEN 1
			ELSE 0
		END) / COUNT(*),
	2) AS failure_rate,
	
	ROUND(
		100.0 * SUM(CASE
			WHEN transaction_status = 'Pending' THEN 1
			ELSE 0
		END) / COUNT(*),
	2) AS pending_rate

FROM transactions
GROUP BY tType
ORDER BY failure_rate DESC;


-- 3. Transaction performance by payment method
SELECT
	transaction_type AS tType,
	
	payment_method AS PayMeth,
	
	COUNT(*) AS total_transactions,
	
	COUNT(DISTINCT user_id) AS unique_users,
	
	SUM(CASE
			WHEN transaction_status = 'Success' THEN 1
			ELSE 0
		END
	) AS total_success_trx,
	
	SUM(CASE
			WHEN transaction_status = 'Failed' THEN 1
			ELSE 0
		END
	) AS total_failed_trx,
	
	SUM(CASE
			WHEN transaction_status = 'Pending' THEN 1
			ELSE 0
		END
	) AS total_pending_trx,
	
	ROUND(
		100.0 * SUM(CASE
			WHEN transaction_status = 'Success' THEN 1
			ELSE 0
		END) / COUNT(*),
	2) AS success_rate,
	
	ROUND(
		100.0 * SUM(CASE
			WHEN transaction_status = 'Failed' THEN 1
			ELSE 0
		END) / COUNT(*),
	2) AS failure_rate,
	
	ROUND(
		100.0 * SUM(CASE
			WHEN transaction_status = 'Pending' THEN 1
			ELSE 0
		END) / COUNT(*),
	2) AS pending_rate

FROM transactions
GROUP BY
	tType,
	PayMeth
ORDER BY failure_rate DESC;


-- 4. Monthly transaction performance
SELECT *
FROM transactions;

SELECT
	STRFTIME('%Y-%m', transaction_ts) AS trx_month,
	
	COUNT(*) AS total_transactions,
	
	COUNT(DISTINCT user_id) AS unique_users,
	
	SUM(CASE
			WHEN transaction_status = 'Success' THEN 1
			ELSE 0
		END
	) AS total_success_trx,
	
	SUM(CASE
			WHEN transaction_status = 'Failed' THEN 1
			ELSE 0
		END
	) AS total_failed_trx,
	
	SUM(CASE
			WHEN transaction_status = 'Pending' THEN 1
			ELSE 0
		END
	) AS total_pending_trx,
	
	ROUND(
		100.0 * SUM(CASE
			WHEN transaction_status = 'Success' THEN 1
			ELSE 0
		END) / COUNT(*),
		2
	) AS success_rate,
	
	ROUND(
		100.0 * SUM(CASE
			WHEN transaction_status = 'Failed' THEN 1
			ELSE 0
		END) / COUNT(*),
		2
	) AS failure_rate,
	
	ROUND(
		100.0 * SUM(CASE
			WHEN transaction_status = 'Pending' THEN 1
			ELSE 0
		END) / COUNT(*),
		2
	) AS pending_rate
	
FROM transactions
GROUP BY trx_month
ORDER BY 
	failure_rate DESC,
	trx_month ASC;

	

-- 5. Transaction value analysis
SELECT
	transaction_type AS tType,
	amount,
	transaction_status,
	COUNT(*) AS total_transactions,
	
	SUM(amount) AS total_amount_trx,
	
	ROUND(AVG(amount),2) AS avg_amount_trx,
	
	MAX(amount) AS max_amount_trx,
	
	MIN(amount) AS min_amount_trx

FROM transactions
GROUP BY
	tType,
	transaction_status,
	currency
ORDER BY
	tType,
	total_amount_trx DESC;

	
-- 6. KYC-to-transaction analysis
WITH kyc_approved AS(
	SELECT
		user_id,
		MIN(kyc_approved_ts) AS first_approved_ts
	FROM kyc_records
	WHERE kyc_approved_ts IS NOT NULL
	GROUP BY user_id
),

activation_funnel AS(
	SELECT
		COUNT(DISTINCT k.user_id) AS approved_users,
		
		COUNT(DISTINCT t.user_id) AS success_trx_users,
		
		COUNT(DISTINCT CASE
			WHEN t.transaction_type = 'Deposit'
			THEN t.user_id
		END) AS success_deposit_users
	
	FROM kyc_approved AS k
	
	LEFT JOIN transactions AS t
		ON k.user_id = t.user_id
		AND t.transaction_status = 'Success'
		AND t.transaction_ts >= k.first_approved_ts
)

SELECT
	approved_users,
	success_trx_users,
	success_deposit_users,
	
	approved_users - success_trx_users
		AS users_nonsuccesful,
		
	success_trx_users - success_deposit_users
		AS success_noDepo_users,
	
	ROUND(
		100.0 * success_trx_users / approved_users,
		2
	) AS trx_conversion_rate,
	
	
	ROUND(
		100.0 * success_deposit_users / approved_users,
		2
	) AS deposit_conversion_rate
	
FROM activation_funnel;