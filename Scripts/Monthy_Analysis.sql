SELECT 
	TO_CHAR(order_date, 'YYYY-MM') AS year_month,
	SUM(total_revenue) AS cohort_revenue,
	COUNT(DISTINCT customerkey) AS number_of_customers,
	ROUND(AVG(total_revenue), 2) AS average_revenue
FROM
	cohort_analysis
WHERE
	order_date = first_purchase_date
GROUP BY 
	year_month 
ORDER BY
	year_month

