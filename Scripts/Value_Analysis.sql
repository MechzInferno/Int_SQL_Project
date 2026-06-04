WITH remove_duplicates AS (
    SELECT
        cohort_analysis.customerkey AS customerkey,
        cohort_analysis.customer_full_name AS customer_full_name,
        cohort_analysis.total_revenue AS total_revenue
    FROM
        cohort_analysis
    GROUP BY
        cohort_analysis.customerkey,
        cohort_analysis.customer_full_name,
        cohort_analysis.total_revenue
    ORDER BY
        cohort_analysis.total_revenue DESC
), percentiles AS (
    SELECT
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY remove_duplicates.total_revenue) AS upper_quartile,
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY remove_duplicates.total_revenue) AS lower_quartile
    FROM
        remove_duplicates
)


SELECT
    CASE
        WHEN remove_duplicates.total_revenue > percentiles.upper_quartile THEN 'High Value'
        WHEN remove_duplicates.total_revenue BETWEEN percentiles.lower_quartile AND percentiles.upper_quartile THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_value,
    ROUND(AVG(remove_duplicates.total_revenue), 2) AS average_for_cohort,
    COUNT(remove_duplicates.customerkey) AS number_in_cohort,
    ROUND(SUM(remove_duplicates.total_revenue)/(SUM(SUM(remove_duplicates.total_revenue)) OVER()), 3) AS percentage_for_cohort,
    SUM(remove_duplicates.total_revenue) AS total_for_cohort,
    SUM(SUM(remove_duplicates.total_revenue)) OVER() total_for_all_customers
FROM
    remove_duplicates CROSS JOIN percentiles
GROUP BY
    customer_value
ORDER BY
    average_for_cohort DESC
