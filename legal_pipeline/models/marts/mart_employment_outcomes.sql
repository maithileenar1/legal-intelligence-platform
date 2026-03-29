{{ config(materialized='table') }}

SELECT
    decision_year,
    decision_month,
    jurisdiction,
    outcome_category,
    case_complexity,
    COUNT(*)                                    AS total_cases,
    SUM(CASE WHEN applicant_won = TRUE THEN 1 ELSE 0 END)  AS cases_won,
    ROUND(100.0 * SUM(CASE WHEN applicant_won = TRUE THEN 1 ELSE 0 END) 
          / COUNT(*), 1)                        AS win_rate_pct
FROM {{ ref('int_legal_cases_enriched') }}
WHERE domain = 'Employment'
GROUP BY decision_year, decision_month, jurisdiction, 
         outcome_category, case_complexity