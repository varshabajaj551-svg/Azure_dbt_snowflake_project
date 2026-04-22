{{
    config(
        alias='PLT_OTP_NETWORK_DAILY'
    )
}}

WITH grouped AS (
    SELECT
        FLIGHT_DATE,
        ROUTE_KEY,
        ORIGIN_AIRPORT,
        DESTINATION_AIRPORT,
        AIRCRAFT_TYPE,
        COUNT(*)                            AS DEPARTURES,
        COUNT_IF(CANCELLATION_FLAG = 'Yes') AS CANCELLATIONS,
        COUNT_IF(DIVERSION_FLAG = 'Yes')    AS DIVERSIONS,
        COUNT_IF(OTP_15_FLAG = 'Yes')       AS OTP_FLIGHTS,
        AVG(DEP_DELAY_MIN)                  AS AVG_DEP_DELAY_MIN,
        AVG(ARR_DELAY_MIN)                  AS AVG_ARR_DELAY_MIN,
        SUM(GREATEST(ARR_DELAY_MIN, 0))     AS TOTAL_DELAY_MIN,
        COUNT_IF(DELAY_GROUP = 'Engineering') AS ENGINEERING_DELAY_FLIGHTS,
        COUNT_IF(DELAY_GROUP = 'Crew')        AS CREW_DELAY_FLIGHTS
    FROM {{ source('gold', 'fact_flight_operations') }}
    GROUP BY 1, 2, 3, 4, 5
),

top_delay AS (
    SELECT
        FLIGHT_DATE,
        ROUTE_KEY,
        AIRCRAFT_TYPE,
        DELAY_GROUP,
        ROW_NUMBER() OVER (
            PARTITION BY FLIGHT_DATE, ROUTE_KEY, AIRCRAFT_TYPE
            ORDER BY COUNT(*) DESC
        ) AS RN
    FROM {{ source('gold', 'fact_flight_operations') }}
    WHERE DELAY_GROUP IS NOT NULL
    GROUP BY 1, 2, 3, 4
)

SELECT
    g.FLIGHT_DATE,
    g.ROUTE_KEY,
    g.ORIGIN_AIRPORT,
    g.DESTINATION_AIRPORT,
    g.AIRCRAFT_TYPE,
    g.DEPARTURES,
    g.CANCELLATIONS,
    g.DIVERSIONS,
    g.OTP_FLIGHTS,
    ROUND(g.AVG_DEP_DELAY_MIN, 1)                              AS AVG_DEP_DELAY_MIN,
    ROUND(g.AVG_ARR_DELAY_MIN, 1)                              AS AVG_ARR_DELAY_MIN,
    g.TOTAL_DELAY_MIN,
    t.DELAY_GROUP                                              AS TOP_DELAY_GROUP,
    ROUND((g.OTP_FLIGHTS / NULLIF(g.DEPARTURES, 0)) * 100, 1) AS OTP_PCT,
    g.ENGINEERING_DELAY_FLIGHTS,
    g.CREW_DELAY_FLIGHTS
FROM grouped g
LEFT JOIN top_delay t
    ON  g.FLIGHT_DATE   = t.FLIGHT_DATE
    AND g.ROUTE_KEY     = t.ROUTE_KEY
    AND g.AIRCRAFT_TYPE = t.AIRCRAFT_TYPE
    AND t.RN = 1
