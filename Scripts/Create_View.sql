/*
DROP VIEW cohort_analysis;
CREATE VIEW cohort_analysis AS
*/

WITH the_cte AS (
	SELECT
		customer.customerkey AS customerkey,
		CONCAT(TRIM(customer.givenname), ' ', TRIM(customer.surname)) AS customer_full_name,
		ROUND(CAST(SUM(sales.quantity * sales.netprice * sales.exchangerate) AS NUMERIC), 2) AS revenue_per_transaction,
		COUNT(sales.orderkey) AS number_of_purchases_per_transaction,
		EXTRACT(YEAR FROM MIN(sales.orderdate) OVER(PARTITION BY customer.customerkey)) AS cohort_year,
		sales.orderdate AS order_date,
		MIN(sales.orderdate) OVER(PARTITION BY customer.customerkey) AS first_purchase_date,
		customer.age AS customer_age,
		customer.countryfull AS country_of_origin
	FROM
		customer LEFT JOIN sales ON sales.customerkey = customer.customerkey
	GROUP BY
		customer.customerkey,
		customer.givenname,
		customer.surname,
		customer.age,
		customer.countryfull,
		sales.orderdate
	HAVING
		SUM(sales.quantity * sales.netprice * sales.exchangerate) IS NOT NULL
	ORDER BY
		customerkey DESC
)

SELECT
	the_cte.customerkey,
	the_cte.customer_full_name,
	SUM(the_cte.revenue_per_transaction) OVER(PARTITION BY the_cte.customerkey) AS total_revenue,
	SUM(the_cte.number_of_purchases_per_transaction) OVER(PARTITION BY the_cte.customerkey) AS total_number_of_purchases,
	the_cte.customer_age,
	the_cte.country_of_origin,
	the_cte.order_date,
	the_cte.first_purchase_date,
	the_cte.cohort_year
FROM
	the_cte
ORDER BY
	total_number_of_purchases DESC,
	the_cte.order_date