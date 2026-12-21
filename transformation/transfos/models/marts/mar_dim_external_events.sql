-- Select the most impactful events per countries

-- Calculate the average impact score by event first
WITH most_impactful_events AS (
    SELECT 
            event_country,
            event_name,
            AVG(impact_score) AS avg_impact_score_for_the_event
    FROM 
            {{ ref('int_dim_external_events') }}
    GROUP BY 
            event_country,
            event_name 
    -- Get the highest scores first, printing the most impactful events at the top
)

SELECT 
-- Remove duplicates with DISTINCT because the conversion of the date column to a column containing only the month may leads to duplicates
        DISTINCT
        events_details.event_country,
        -- Get the usual month of the event to identify patterns
        TO_CHAR(events_details.event_date, 'Mon') as event_usual_month,
        events_details.event_type,
        events_details.event_name,
        events_calculation.avg_impact_score_for_the_event
FROM 
        {{ ref('int_dim_external_events') }} events_details
NATURAL JOIN 
        most_impactful_events events_calculation
WHERE 
        -- Some null values for months may create duplicates or partial information
        event_usual_month IS NOT NULL
QUALIFY 
        -- Rank the rows based the highest impact score for each country and month of event. Keep only the most impactful event
        DENSE_RANK() OVER (PARTITION BY event_country, event_usual_month ORDER BY avg_impact_score_for_the_event DESC) = 1
ORDER BY 
        events_details.event_country,
        events_calculation.avg_impact_score_for_the_event DESC

