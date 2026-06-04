WITH get_complete_last_date AS (
    SELECT
        MAX(cohort_analysis.order_date) AS complete_last_date
    FROM
        cohort_analysis
 ), get_customers AS (
    SELECT
        cohort_analysis.customerkey AS customerkey,
        cohort_analysis.customer_full_name AS customer_full_name,
        MAX(cohort_analysis.order_date) AS last_order_date,
        get_complete_last_date.complete_last_date AS complete_last_date,
        cohort_analysis.first_purchase_date AS first_order_date, 
        cohort_analysis.cohort_year AS cohort_year
    FROM
        cohort_analysis CROSS JOIN get_complete_last_date
    GROUP BY
        cohort_analysis.customerkey,
        cohort_analysis.cohort_year,
        cohort_analysis.customer_full_name,
        cohort_analysis.first_purchase_date,
        get_complete_last_date.complete_last_date
), set_customer_status AS (
    SELECT
        get_customers.customerkey AS customerkey,
        get_customers.customer_full_name AS customer_full_name,
        get_customers.last_order_date AS last_order_date,
        get_customers.first_order_date AS first_order_date,
        get_customers.cohort_year AS cohort_year,
        CASE
            WHEN AGE(get_customers.complete_last_date, get_customers.last_order_date) > INTERVAL '6 months' THEN 'Churned'
            ELSE 'Active'
        END AS retention_status
    FROM
        get_customers
    WHERE
        AGE(get_customers.complete_last_date, get_customers.first_order_date) >  INTERVAL '6 months'
    GROUP BY
        get_customers.customerkey,
        get_customers.cohort_year,
        get_customers.customer_full_name,
        get_customers.last_order_date,
        get_customers.first_order_date,
        get_customers.complete_last_date
    ORDER BY
        get_customers.first_order_date DESC
)

SELECT
    set_customer_status.cohort_year,
    set_customer_status.retention_status AS retention_status,
    COUNT(set_customer_status.customerkey) AS number_of_customers_in_status,
    SUM(COUNT(set_customer_status.customerkey)) OVER(PARTITION BY cohort_year) AS total_number_of_customers,
    ROUND(COUNT(set_customer_status.customerkey)/(SUM(COUNT(set_customer_status.customerkey)) OVER(PARTITION BY cohort_year)), 3) AS percentage_in_status
FROM
    set_customer_status
GROUP BY
    set_customer_status.cohort_year,
    set_customer_status.retention_status