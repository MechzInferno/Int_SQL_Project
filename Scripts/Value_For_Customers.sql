WITH percentiles AS (
    SELECT
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY cohort_analysis.total_revenue) AS upper_quartile,
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY cohort_analysis.total_revenue) AS lower_quartile
    FROM
        cohort_analysis
)

SELECT
    cohort_analysis.customerkey,
    cohort_analysis.customer_full_name,
    cohort_analysis.total_revenue,
    CASE
        WHEN cohort_analysis.total_revenue > percentiles.upper_quartile  THEN 'High Value'
        WHEN cohort_analysis.total_revenue BETWEEN percentiles.lower_quartile AND percentiles.upper_quartile THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_value,
    DENSE_RANK() OVER(ORDER BY cohort_analysis.total_revenue DESC)
FROM
    cohort_analysis CROSS JOIN percentiles
GROUP BY
    cohort_analysis.customerkey,
    cohort_analysis.customer_full_name,
    cohort_analysis.total_revenue,
    percentiles.upper_quartile,
    percentiles.lower_quartile
ORDER BY
    cohort_analysis.total_revenue DESC