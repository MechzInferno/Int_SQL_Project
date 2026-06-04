WITH remove_duplicates AS(
    SELECT
        cohort_analysis.customerkey AS customerkey,
        cohort_analysis.total_revenue AS customer_revenue,
        cohort_analysis.cohort_year AS cohort_year
    FROM
        cohort_analysis
    GROUP BY
        cohort_analysis.customerkey,
        cohort_analysis.cohort_year,
        cohort_analysis.total_revenue
    ORDER BY
        cohort_analysis.customerkey
)

SELECT
    remove_duplicates.cohort_year AS cohort_year,
    ROUND(AVG(remove_duplicates.customer_revenue), 2) AS average_revenue_per_cohort,
    SUM(remove_duplicates.customer_revenue) AS total_revenue_per_cohort,
    SUM(SUM(remove_duplicates.customer_revenue)) OVER() AS complete_total_revenue,
    ROUND(SUM(remove_duplicates.customer_revenue)/(SUM(SUM(remove_duplicates.customer_revenue)) OVER()), 3) AS percentage_for_cohort
FROM
    remove_duplicates
GROUP BY
    remove_duplicates.cohort_year
ORDER BY
    cohort_year
