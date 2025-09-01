SELECT
	cohort_year,
	COUNT(DISTINCT customerkey) AS total_customers,
	SUM(total_net_revenue) AS total_revenue,
	SUM(total_net_revenue) / COUNT(DISTINCT customerkey) AS customer_revenue		--total_customers divided by total revenue = customer revenue
FROM 
	cohort_analysis AS ca
WHERE orderdate = first_purchase_date
GROUP BY
	cohort_year