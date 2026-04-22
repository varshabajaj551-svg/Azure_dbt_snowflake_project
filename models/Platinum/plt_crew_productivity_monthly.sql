{{
    config(
        alias='PLT_CREW_PRODUCTIVITY_MONTHLY'
    )
}}

WITH roster_changes AS (
    SELECT
        CREW_ID,
        MONTH_KEY,
        COUNT_IF(ROSTER_CHANGE_FLAG = 'Yes') AS ROSTER_CHANGE_COUNT
    FROM {{ source('gold', 'fact_crew_roster_daily') }}
    GROUP BY 1, 2
)

SELECT
    m.*,
    CASE
        WHEN m.FATIGUE_RISK_SCORE >= 7
          OR m.SICK_LEAVE_DAYS    >= 4
          OR m.REST_VIOLATIONS    >= 2 THEN 'Yes'
        ELSE 'No'
    END AS WELLBEING_ALERT_FLAG,

    CASE
        WHEN m.BLOCK_HOUR_UTILIZATION_PCT <  60  THEN 'LOW'
        WHEN m.BLOCK_HOUR_UTILIZATION_PCT <  85  THEN 'NORMAL'
        WHEN m.BLOCK_HOUR_UTILIZATION_PCT < 100  THEN 'HIGH'
        ELSE 'OVERSTRETCHED'
    END AS UTILIZATION_BAND,

    COALESCE(r.ROSTER_CHANGE_COUNT, 0) AS ROSTER_CHANGE_COUNT

FROM {{ source('gold', 'fact_crew_monthly_summary') }} m
LEFT JOIN roster_changes r
    ON  m.CREW_ID   = r.CREW_ID
    AND m.MONTH_KEY = r.MONTH_KEY
