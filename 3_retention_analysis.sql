WITH customer_last_purchase AS (
	SELECT
		customerkey,
		cleaned_name,
		orderdate,
		ROW_NUMBER() OVER (PARTITION BY customerkey ORDER BY orderdate DESC) AS rn,		--row number indicates most recent purchase. ORDER BY DESC so 1's indicate the most purchase
		first_purchase_date,
		cohort_year
	FROM
		cohort_analysis
), churned_customers AS (

	SELECT
		customerkey,
		cleaned_name,
		orderdate AS last_purchase_date,
		CASE
			WHEN orderdate < (SELECT MAX(orderdate) FROM sales) - INTERVAL '6 months' THEN 'Churned'		--invoke SELECT MAX() so when we get new data dump, it will always update for the newest max purchase date
			ELSE 'Active'
		END AS customer_status,
		cohort_year
	FROM
		customer_last_purchase
	WHERE rn = 1
		AND first_purchase_date < (SELECT MAX(orderdate) FROM sales) - INTERVAL '6 months'		--So we can filter out customers who first purchase date is still within 6 months of last purchase date (AKA a new customer) for less biased data
)

SELECT
	cohort_year,
	customer_status,
	--We need one aggregation for the GROUP BY and one aggregation for the Window Function
	COUNT(customerkey) AS num_customers,
	--We partition by cohort year so that the values in status_percentage accurately reflect the percentage of customers (sum = 1) for each cohort year
	SUM(COUNT(customerkey)) OVER (PARTITION BY cohort_year) AS total_customers,		--window function to expand since window functions are applied after the aggregation
	ROUND(COUNT(customerkey) / SUM(COUNT(customerkey)) OVER (PARTITION BY cohort_year), 2) AS status_percentage	-- num_customers divided by total_customers to see percentage of churned customers vs active customers to the total amount of customers
FROM
	churned_customers
GROUP BY
	cohort_year,
	customer_status

/*
- This query was used to get the last date available from the dataset since if we were to filter based on current time, it will
inaccurately tell us that every customer has churned since it's been over 6 months
- In this case, the last date in the data is 2024-04-20
SELECT
	MAX(orderdate)
FROM 
	sales;
*/