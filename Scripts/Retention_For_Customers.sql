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
        cohort_analysis.first_purchase_date AS first_order_date
    FROM
        cohort_analysis CROSS JOIN get_complete_last_date
    GROUP BY
        cohort_analysis.customerkey,
        cohort_analysis.customer_full_name,
        cohort_analysis.first_purchase_date,
        get_complete_last_date.complete_last_date
)

SELECT
    get_customers.customerkey AS customerkey,
    get_customers.customer_full_name AS customer_full_name,
    get_customers.last_order_date AS last_order_date,
    get_customers.first_order_date AS first_order_date,
    CASE
        WHEN AGE(get_customers.complete_last_date, get_customers.last_order_date) > INTERVAL '1 year' THEN 'Churned'
        ELSE 'Active'
    END AS retention_status
FROM
    get_customers
WHERE
    AGE(get_customers.complete_last_date, get_customers.first_order_date) >  INTERVAL '1 year'
GROUP BY
    get_customers.customerkey,
    get_customers.customer_full_name,
    get_customers.last_order_date,
    get_customers.first_order_date,
    get_customers.complete_last_date