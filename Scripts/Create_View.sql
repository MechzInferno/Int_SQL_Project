-- CREATE VIEW cohort_analysis AS
SELECT
	customer.customerkey,
	customer.givenname AS first_name,
	customer.surname AS last_name,
	ROUND(CAST(SUM(sales.quantity * sales.netprice * sales.exchangerate) AS NUMERIC), 2) AS total_revenue,
	COUNT(sales.orderkey) AS number_of_purchases,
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