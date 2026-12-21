-- Start by filling existing null values and replace them by the expression 'Unknown value'
WITH external_events_with_null_values_filled AS
(
    SELECT
            date,
            impact_score,
            {{ input_unknown_value_for_null([
                'country',
                'region',
                'event_name',
                'event_type',
                'source'
            ]) }}
    FROM
            {{ source('raw', 'external_events') }}
),

-- Remove duplicates from the table
external_events_with_null_values_filled_and_no_duplicates AS
(
    SELECT
            DISTINCT *
    FROM
            external_events_with_null_values_filled
)

SELECT
        ----- Date --------
        {{ correct_date_format('date') }} AS event_date,
        ----- Geographical details --------
        CAST(country AS VARCHAR) AS event_country,
        CAST(region AS VARCHAR) AS event_region,
        ----- Events details --------
        CAST(event_type AS VARCHAR) AS event_type,
        CAST(event_name AS VARCHAR) AS event_name,
        ----- KPI --------
        CAST(impact_score AS float) AS impact_score,
        CAST(source AS VARCHAR) AS source
FROM
        external_events_with_null_values_filled_and_no_duplicates
