-- Keep one row per leg. No shipment quantity or customs value is available.
SELECT
    l.*,
    CASE
        WHEN currency = 'USD' THEN fixed_cost
        WHEN currency = 'CAD' AND fx_usd_to_cad > 0 THEN fixed_cost / fx_usd_to_cad
    END AS fixed_cost_usd,
    variable_cost_per_case IS NULL AS is_case_rate_missing,
    CASE WHEN leg_no > 1 THEN
        leg_no = LAG(leg_no) OVER (PARTITION BY shipment_id ORDER BY leg_no) + 1
        AND origin = LAG(destination) OVER (PARTITION BY shipment_id ORDER BY leg_no)
    END AS is_leg_continuous
FROM {{ ref('raw_fct_logistics_costs') }} AS l
