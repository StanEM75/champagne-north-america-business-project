SELECT
    shipment_id,
    CAST(leg_no AS INTEGER) AS leg_no,
    origin,
    destination,
    country,
    mode AS transport_mode,
    CAST(distance_km AS NUMBER(18, 3)) AS distance_km,
    CAST(lead_time_days AS INTEGER) AS lead_time_days,
    CAST(fixed_cost AS NUMBER(18, 2)) AS fixed_cost,
    CAST(variable_cost_per_case AS NUMBER(18, 4)) AS variable_cost_per_case,
    currency,
    CAST(duties_rate AS NUMBER(18, 6)) AS duties_rate,
    CAST(fx_usd_to_cad AS NUMBER(18, 6)) AS fx_usd_to_cad,
    incoterms
FROM {{ source('raw', 'logistics_costs') }}
