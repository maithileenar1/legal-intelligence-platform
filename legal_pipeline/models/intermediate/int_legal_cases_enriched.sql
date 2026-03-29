WITH staged AS (
    SELECT * FROM {{ ref('stg_legal_cases') }}
),
enriched AS (
    SELECT
        case_id,
        domain,
        jurisdiction,
        source_system,
        decision_date,
        decision_year,
        decision_month,
        citation,
        source_url,
        full_text,
        text_length,

        -- Classify outcome from text
        CASE
            WHEN UPPER(full_text) LIKE '%APPLICATION IS DISMISSED%'
              OR UPPER(full_text) LIKE '%APPEAL IS DISMISSED%'
              OR UPPER(full_text) LIKE '%CLAIM IS DISMISSED%'
            THEN 'Dismissed'
            WHEN UPPER(full_text) LIKE '%APPLICATION IS ALLOWED%'
              OR UPPER(full_text) LIKE '%APPEAL IS ALLOWED%'
              OR UPPER(full_text) LIKE '%APPLICATION GRANTED%'
            THEN 'Allowed'
            WHEN UPPER(full_text) LIKE '%MATTER IS SETTLED%'
              OR UPPER(full_text) LIKE '%CONSENT ORDERS%'
            THEN 'Settled'
            WHEN UPPER(full_text) LIKE '%DECISION IS AFFIRMED%'
              OR UPPER(full_text) LIKE '%AFFIRM THE DECISION%'
            THEN 'Affirmed'
            WHEN UPPER(full_text) LIKE '%DECISION IS SET ASIDE%'
              OR UPPER(full_text) LIKE '%SET ASIDE THE DECISION%'
            THEN 'Set aside'
            ELSE 'Other'
        END AS outcome_category,

        -- Was applicant successful
        CASE
            WHEN UPPER(full_text) LIKE '%APPLICATION IS ALLOWED%'
              OR UPPER(full_text) LIKE '%APPEAL IS ALLOWED%'
              OR UPPER(full_text) LIKE '%APPLICATION GRANTED%'
              OR UPPER(full_text) LIKE '%SET ASIDE THE DECISION%'
            THEN TRUE
            WHEN UPPER(full_text) LIKE '%APPLICATION IS DISMISSED%'
              OR UPPER(full_text) LIKE '%APPEAL IS DISMISSED%'
              OR UPPER(full_text) LIKE '%AFFIRM THE DECISION%'
            THEN FALSE
            ELSE NULL
        END AS applicant_won,

        -- Complexity bucket
        CASE
            WHEN text_length < 5000  THEN 'Short'
            WHEN text_length < 20000 THEN 'Medium'
            ELSE 'Long'
        END AS case_complexity

    FROM staged
)
SELECT * FROM enriched