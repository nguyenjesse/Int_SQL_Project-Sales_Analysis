WITH customer_ltv AS (
	SELECT
		customerkey,
		cleaned_name,
		SUM(total_net_revenue) AS total_ltv
	FROM
		cohort_analysis
	GROUP BY
		customerkey,
		cleaned_name
), customer_segments AS (

	SELECT
		PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_ltv) AS ltv_25th_percentile,		--Here we are finding and defining the 25th percentile so we are not hard coding the revenue value ~843
		PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_ltv) AS ltv_75th_percentile		--Here we are finding and defining the 75th percentile so we are not hard coding the revenue value ~5584
	FROM customer_ltv
), segment_values AS (

	SELECT
		c.*,
		/*Case statement to bucket the ltv values into different ltv categories*/
		CASE
			WHEN c.total_ltv < cs.ltv_25th_percentile THEN '1 - Low-Value'
			WHEN c.total_ltv <= cs.ltv_75th_percentile THEN '2 - Mid-Value'
			ELSE '3 - High-Value'
		END AS customer_segment
		
	FROM customer_ltv AS c,
		customer_segments AS cs
)

SELECT
	customer_segment,	--calling the bucket column with the CASE statement
	SUM(total_ltv) AS total_ltv, 	--finds the total revenue per customer value tier
	COUNT(customerkey) AS customer_count,	--finds amount of customers in each ltv value tier
	SUM(total_ltv) / COUNT(customerkey) AS avg_ltv	--finds average LTV per value tier
	
FROM 
	segment_values
GROUP BY
	customer_segment
ORDER BY
	customer_segment DESC