# 1 overall conversion rate
SELECT
 COUNT(*)AS total_sessions,
 SUM(CASE WHEN Drop_off_Stage='Success' THEN 1 ELSE 0 END)AS purchases,
 ROUND(
      100.0*SUM(CASE WHEN Drop_off_stage='Success'THEN 1 ELSE 0 END)/ COUNT(*),
	  1
	  )AS conversion_pct 
FROM cart_sessions;

#2 session by funnel stage 
SELECT
    LOWER(TRIM(Drop_off_Stage)) AS stage,
    COUNT(*) AS total_sessions
FROM cart_sessions
GROUP BY LOWER(TRIM(Drop_off_Stage))
ORDER BY total_sessions DESC;

#3 Cart Abandonment by Prime Status
SELECT
    CASE
        WHEN LOWER(TRIM(Prime_Member_Status)) = 'prime' THEN 'Prime'
        WHEN LOWER(TRIM(Prime_Member_Status)) = 'non-prime' THEN 'Non-Prime'
        ELSE 'Unknown'
    END AS prime_status,
    COUNT(*) AS cart_sessions,
    SUM(CASE WHEN LOWER(TRIM(Drop_off_Stage)) != 'success'
        THEN 1 ELSE 0 END) AS abandoned_sessions,
    ROUND(
        100.0 * SUM(CASE WHEN LOWER(TRIM(Drop_off_Stage)) != 'success'
        THEN 1 ELSE 0 END) / COUNT(*), 1
    ) AS abandonment_pct
FROM cart_sessions
WHERE Items_in_Cart > 0
GROUP BY prime_status;

# 4 revanue at risk by trafiic source
SELECT
    LOWER(TRIM(Traffic_Source)) AS traffic_source,
    COUNT(*) AS abandoned_sessions,
    ROUND(SUM(Total_Cart_Value), 2) AS revenue_at_risk
FROM cart_sessions
WHERE Items_in_Cart > 0
AND LOWER(TRIM(Drop_off_Stage)) != 'success'
AND Total_Cart_Value BETWEEN 0.01 AND 1000
GROUP BY LOWER(TRIM(Traffic_Source))
ORDER BY revenue_at_risk DESC;

# 5 customer segments
SELECT
    customer_segment,
    COUNT(*) AS total_sessions,
    ROUND(SUM(
        CASE
            WHEN Total_Cart_Value BETWEEN 0 AND 1000
            AND Items_in_Cart <= 20
            THEN Total_Cart_Value
            ELSE 0
        END
    ), 2) AS total_cart_value
FROM (
    SELECT
        CASE
            WHEN Items_in_Cart = 0 THEN 'Browsers'
            WHEN LOWER(TRIM(Drop_off_Stage)) = 'success'
                THEN 'Purchasers'
            WHEN Total_Cart_Value IS NULL
                OR TRIM(CAST(Total_Cart_Value AS TEXT)) = ''
                THEN 'Value Missing'
            WHEN Total_Cart_Value < 0
                OR Total_Cart_Value > 1000
                OR Items_in_Cart > 20
                THEN 'Value Outlier'
            WHEN Total_Cart_Value < 50
                THEN 'Low-Value Abandoners'
            WHEN Total_Cart_Value < 150
                THEN 'Mid-Value Abandoners'
            ELSE 'High-Value Abandoners'
        END AS customer_segment,
        Total_Cart_Value,
        Items_in_Cart
    FROM cart_sessions
)
GROUP BY customer_segment
ORDER BY total_sessions DESC;

