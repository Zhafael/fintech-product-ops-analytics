-- 1. Overall KYC status distribution
SELECT
	kyc_status, 
	COUNT(*) AS total_records,
	COUNT(DISTINCT user_id) AS unique_users,
	ROUND(
		100.0 * COUNT(*) /
		SUM(COUNT(*)) OVER(),
		2
	) AS status_share
FROM kyc_records
GROUP BY
	kyc_status
ORDER BY
	total_records DESC;
	

-- 2. Overall KYC funnel conversion analysis
SELECT
	COUNT(DISTINCT CASE
		WHEN kyc_started_ts IS NOT NULL
		THEN user_id
	END) AS kyc_started,
	COUNT(DISTINCT CASE
		WHEN kyc_submitted_ts IS NOT NULL
		THEN user_id
	END) AS kyc_submitted,
	COUNT(DISTINCT CASE
		WHEN kyc_approved_ts IS NOT NULL
		THEN user_id
	END) AS kyc_approved
FROM kyc_records;


-- 3. KYC conversion & drop off rate
WITH kyc_funnel AS (
	SELECT
		COUNT(DISTINCT CASE
			WHEN kyc_started_ts IS NOT NULL
			THEN user_id
		END) AS kyc_started,
		
		COUNT(DISTINCT CASE
			WHEN kyc_submitted_ts IS NOT NULL
			THEN user_id
		END) AS kyc_submitted,
		
		COUNT(DISTINCT CASE
			WHEN kyc_approved_ts IS NOT NULL
			THEN user_id
		END) AS kyc_approved
	FROM kyc_records
)

SELECT
	kyc_started,
	kyc_submitted,
	kyc_approved,
	
	kyc_started - kyc_submitted 
		 AS submission_dropoff,
		
	kyc_submitted - kyc_approved
		AS approval_dropoff,
		
	ROUND(
		100.0 * kyc_submitted / kyc_started,
		2
	) AS submission_rate,
	
	ROUND(
		100.0 * kyc_approved / kyc_submitted,
		2
	) AS approval_conversion_rate,
	
	ROUND(
		100.0 * (kyc_submitted - kyc_approved)
		/ kyc_submitted,
		2
	) AS approval_dropOff_rate,
	
	ROUND(
		100.0 * (kyc_started - kyc_submitted)
		/ kyc_started,
		2
	) AS submission_dropOff_rate,
	
	ROUND(
		100.0 * kyc_approved / kyc_started,
		2
	) AS overall_completion_rate

FROM kyc_funnel;


-- 4.1 Registration-to-KYC relationship validation
WITH registration_completed AS(
	SELECT
		user_id,
		MIN(event_ts) AS registration_completed_ts
	FROM events
	WHERE event_name = 'registration_completed'
	GROUP BY user_id
),

kyc_started AS (
	SELECT
		user_id,
		MIN(kyc_started_ts) AS firstKYC_started
	FROM kyc_records
	WHERE kyc_started_ts IS NOT NULL
	GROUP BY user_id
)

SELECT
	COUNT(*) AS total_kyc_users,
	COUNT(r.user_id) AS users_completeReg,
	
	SUM(CASE
		WHEN k.firstKYC_started < r.registration_completed_ts
		THEN 1
		ELSE 0
	END
	) AS kycStart_beforeRegComplete
FROM kyc_started AS k

LEFT JOIN registration_completed AS r
	ON k.user_id = r.user_id;


-- 4.2  Registration-to-KYC conversion analysis
WITH registration_completed AS (
	SELECT
		user_id,
		MIN(event_ts) AS registration_completed
	FROM events
	WHERE event_name = 'registration_completed'
	GROUP BY user_id
),
kyc_started AS (
	SELECT
		user_id,
		MIN(kyc_started_ts) AS firstKYC_started
	FROM kyc_records
	WHERE kyc_started_ts IS NOT NULL
	GROUP BY user_id
)

SELECT
	COUNT(r.user_id) AS reg_completed,
	COUNT(k.user_id) AS kyc_started,
	COUNT(r.user_id) - COUNT(k.user_id)
		AS kyc_init_dropoff,
		
	ROUND(
		100.0 * COUNT(k.user_id)
		/ COUNT(r.user_id),
		2
	) AS kyc_init_conversionRate,
	
	ROUND(
		100.0 * (COUNT(r.user_id) - COUNT(k.user_id))
		/ COUNT(r.user_id),
		2
	) AS kyc_init_dropOff_rate

FROM registration_completed AS r

LEFT JOIN kyc_started AS k
	ON r.user_id = k.user_id
	AND k.firstKYC_started >= r.registration_completed;
	
	
-- 5. KYC performance by platform
WITH kyc_platform AS (
	SELECT
		u.platform,
		
		COUNT(DISTINCT CASE
			WHEN k.kyc_started_ts IS NOT NULL
			THEN k.user_id
		END) AS kyc_started,
		
		COUNT(DISTINCT CASE
			WHEN k.kyc_submitted_ts IS NOT NULL
			THEN k.user_id
		END) AS kyc_submitted,
		
		COUNT(DISTINCT CASE
			WHEN k.kyc_approved_ts IS NOT NULL
			THEN k.user_id
		END) AS kyc_approved
	FROM kyc_records AS k
	INNER JOIN users AS u
		ON k.user_id = u.user_id
	GROUP BY u.platform
)

SELECT
	platform,
	kyc_started,
	kyc_submitted,
	kyc_approved,
	
	kyc_started - kyc_submitted
		AS submissiion_dropoff,
		
	kyc_submitted - kyc_approved
		AS approval_dropoff,
	
	ROUND(
		100.0*kyc_submitted / kyc_started,
		2
	) AS submission_conversion_rate,
	
	ROUND(
		100.0*kyc_approved / kyc_submitted,
		2
	) AS approval_conversion_rate,
	
	ROUND(
		100.0*kyc_approved / kyc_started,
		2
	) AS overall_completion_rate,
	
	ROUND(
		100.0*(kyc_started - kyc_submitted)
		/ kyc_started,
		2
	) AS submission_dropoff_rate,
	
	ROUND(
		100.0*(kyc_submitted - kyc_approved)
		/ kyc_submitted,
		2
	) AS approval_dropoff_rate
	
FROM kyc_platform
ORDER BY overall_completion_rate DESC;


-- 6.1 Overall kyc process time
SELECT
	ROUND(
		AVG(julianday(kyc_submitted_ts) - julianday(kyc_started_ts)
		) * 24,
		2
	) AS avg_submission_h,
	
	ROUND(
		AVG(julianday(kyc_approved_ts) - julianday(kyc_submitted_ts)
		) * 24,
		2
	)	AS avg_approved_h,
	
	ROUND(
		AVG(julianday(kyc_approved_ts) - julianday(kyc_started_ts)
		) * 24,
		2
	) AS avg_totalProcess_h
FROM kyc_records;


-- 6.2 Minimum & Maximum KYC process time
SELECT
	ROUND(
		MAX(
			julianday(kyc_submitted_ts) - julianday(kyc_started_ts)
			) * 24,
		2
	) AS max_submission_h,
	
	ROUND(
		MIN(
			julianday(kyc_submitted_ts) - julianday(kyc_started_ts)
			) * 24,
		2
	) AS min_submission_h,
	
	ROUND(
		MAX(
			julianday(kyc_approved_ts) - julianday(kyc_submitted_ts)
			) * 24,
		2
	) AS max_approved_h,
	
	ROUND(
		MIN(
			julianday(kyc_approved_ts) - julianday(kyc_submitted_ts)
			) * 24,
		2
	) AS min_approved_h,
	
	ROUND(
		MAX(
			julianday(kyc_approved_ts) - julianday(kyc_started_ts)
			) * 24,
		2
	) AS max_totalKYC_h,
	
	ROUND(
		MIN(
			julianday(kyc_approved_ts) - julianday(kyc_started_ts)
			) * 24,
		2
	) AS min_totalKYC_h
	
FROM kyc_records;
	
	
-- 6.3 AVerage KYC Process Time by platform
SELECT
	u.platform,
	
	ROUND(
		AVG(
			julianday(kyc_submitted_ts) - julianday(kyc_started_ts)
			) * 24,
		2	
	) AS avg_submission_h,
	
	ROUND(
		AVG(
			julianday(kyc_approved_ts) - julianday(kyc_submitted_ts)
			) * 24,
		2
	) AS avg_approval_h,
	
	ROUND(
		AVG(
			julianday(kyc_approved_ts) - julianday(kyc_started_ts)
			) * 24,
		2
	) AS avg_totalKYC_h

FROM kyc_records AS k
INNER JOIN users AS u
	ON k.user_id = u.user_id
GROUP BY u.platform
ORDER BY avg_totalKYC_h DESC;


SELECT *
FROM users

SELECT *
FROM 
	kyc_records,
	users
WHERE
	device_type = 'Mid-range'