WITH source AS (
    SELECT * FROM workspace.default.legal_cases_all
),
cleaned AS (
    SELECT
        version_id                          AS case_id,
        domain,
        jurisdiction,
        source                              AS source_system,
        CAST(date AS TIMESTAMP)             AS decision_date,
        YEAR(CAST(date AS TIMESTAMP))       AS decision_year,
        MONTH(CAST(date AS TIMESTAMP))      AS decision_month,
        citation,
        url                                 AS source_url,
        TRIM(text)                          AS full_text,
        LENGTH(TRIM(text))                  AS text_length
    FROM source
    WHERE version_id IS NOT NULL
    AND LENGTH(TRIM(text)) > 100
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY version_id
        ORDER BY when_scraped DESC
    ) = 1
)
SELECT * FROM cleaned 
