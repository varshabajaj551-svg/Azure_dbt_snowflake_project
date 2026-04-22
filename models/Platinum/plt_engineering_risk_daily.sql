{{
    config(
        alias='PLT_ENGINEERING_RISK_DAILY'
    )
}}

SELECT
    SNAPSHOT_DATE,
    AIRCRAFT_REGISTRATION,
    MAX(AIRCRAFT_TYPE)                                                  AS AIRCRAFT_TYPE,
    COUNT_IF(MEL_CODE IS NOT NULL
             AND COALESCE(STATUS, 'OPEN') <> 'CLOSED')                 AS OPEN_MEL_COUNT,
    ROUND(AVG(COALESCE(RISK_SCORE, 0)), 2)                             AS AVG_RISK_SCORE,
    COUNT_IF(UPPER(COALESCE(RISK_LEVEL, '')) = 'HIGH')                 AS HIGH_RISK_EVENTS,
    COUNT(DISTINCT IMPACTED_FLIGHT_ID)                                  AS FLIGHTS_IMPACTED,
    ROUND(SUM(COALESCE(MAINTENANCE_COST_EST_USD, 0)), 2)               AS MAINTENANCE_COST_EST_USD,
    MIN(PREDICTED_FAILURE_DAYS)                                         AS MIN_DAYS_TO_FAILURE,
    MIN(MEL_DAYS_REMAINING)                                             AS MIN_MEL_DAYS_REMAINING,
    CASE
        WHEN AVG(COALESCE(RISK_SCORE, 0)) >= 7
          OR COUNT_IF(UPPER(COALESCE(RISK_LEVEL, '')) = 'HIGH') > 0
          OR MIN(COALESCE(MEL_DAYS_REMAINING, 999)) <= 3
          OR MIN(COALESCE(PREDICTED_FAILURE_DAYS, 999)) <= 5
        THEN 'Yes'
        ELSE 'No'
    END AS ENGINEERING_ALERT_FLAG

FROM {{ source('gold', 'fact_maintenance_event') }}
GROUP BY 1, 2
