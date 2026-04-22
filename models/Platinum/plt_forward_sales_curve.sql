{{
    config(
        alias='PLT_FORWARD_SALES_CURVE'
    )
}}

SELECT
    b.*,

    b.AI_FORECAST_PAX - b.SEATS_BOOKED AS FORECAST_GAP_PAX,

    CASE
        WHEN (b.AI_FORECAST_PAX - b.SEATS_BOOKED) > 40
             AND b.PRICE_SENSITIVITY_INDEX > 1.2 THEN 'HIGH'
        WHEN (b.AI_FORECAST_PAX - b.SEATS_BOOKED) > 15  THEN 'MEDIUM'
        ELSE 'LOW'
    END AS DEMAND_RISK_BAND,

    CASE
        WHEN b.YOY_BOOKING_VARIANCE_PCT >  5 THEN 'AHEAD'
        WHEN b.YOY_BOOKING_VARIANCE_PCT < -5 THEN 'BEHIND'
        ELSE 'ON_PACE'
    END AS PACE_FLAG

FROM {{ source('gold', 'fact_booking_snapshot') }} b
