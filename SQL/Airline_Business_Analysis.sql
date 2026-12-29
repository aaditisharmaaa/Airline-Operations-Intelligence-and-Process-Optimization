-- Query 1: Validate dataset coverage
SELECT
    Year,
    Month,
    COUNT(*) AS Total_Flights,
    COUNT(DISTINCT Reporting_Airline) AS Total_Airlines,
    MIN(FlightDate) AS Start_Date,
    MAX(FlightDate) AS End_Date
FROM flights
GROUP BY Year, Month
ORDER BY Year, Month;

-- Query 2: Data quality assessment
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE WHEN Reporting_Airline IS NULL
        THEN 1 ELSE 0 END) AS Missing_Airline,

    SUM(CASE WHEN Origin IS NULL OR Dest IS NULL
        THEN 1 ELSE 0 END) AS Missing_Route,

    SUM(Cancelled) AS Cancelled_Flights,

    SUM(Diverted) AS Diverted_Flights,

    SUM(CASE WHEN Cancelled = 0 AND Diverted = 0
        AND ArrDel15 IS NULL
        THEN 1 ELSE 0 END) AS Missing_Arrival_Status

FROM flights;

-- Query 3: Airline performance benchmarking
SELECT
    Reporting_Airline,
    COUNT(*) AS Total_Flights,
    SUM(Cancelled) AS Cancelled_Flights,

    ROUND(100.0 * SUM(Cancelled) / COUNT(*), 2)
        AS Cancellation_Rate_Pct,

    ROUND(100.0 * AVG(
        CASE WHEN Cancelled = 0 AND Diverted = 0
        AND ArrDel15 IN (0, 1)
        THEN 1.0 - ArrDel15 END
    ), 2) AS On_Time_Rate_Pct

FROM flights
GROUP BY Reporting_Airline
ORDER BY On_Time_Rate_Pct DESC;

-- Query 4: Monthly performance of selected airlines
WITH airline_lookup AS (
    SELECT 'DL' AS Code, 'Delta Air Lines' AS Airline
    UNION ALL
    SELECT 'UA', 'United Airlines'
    UNION ALL
    SELECT 'AA', 'American Airlines'
)

SELECT
    a.Airline,
    f.Month,
    COUNT(*) AS Total_Flights,

    ROUND(100.0 * SUM(f.Cancelled) / COUNT(*), 2)
        AS Cancellation_Rate_Pct,

    ROUND(100.0 * AVG(
        CASE WHEN f.Cancelled = 0 AND f.Diverted = 0
        AND f.ArrDel15 IN (0, 1)
        THEN 1.0 - f.ArrDel15 END
    ), 2) AS On_Time_Rate_Pct

FROM flights f
JOIN airline_lookup a
    ON f.Reporting_Airline = a.Code

GROUP BY a.Airline, f.Month
ORDER BY a.Airline, f.Month;

-- Query 5: Reported delay causes by airline
SELECT
    Reporting_Airline,
    ROUND(SUM(CarrierDelay), 0) AS Carrier_Delay_Minutes,
    ROUND(SUM(WeatherDelay), 0) AS Weather_Delay_Minutes,
    ROUND(SUM(NASDelay), 0) AS Air_System_Delay_Minutes,
    ROUND(SUM(SecurityDelay), 0) AS Security_Delay_Minutes,
    ROUND(SUM(LateAircraftDelay), 0) AS Late_Aircraft_Minutes
FROM flights
WHERE Reporting_Airline IN ('DL', 'UA', 'AA')
GROUP BY Reporting_Airline;

-- Query 6: Cancellation causes and percentage contribution
WITH cancellation_summary AS (
    SELECT
        Reporting_Airline,

        CASE CancellationCode
            WHEN 'A' THEN 'Carrier'
            WHEN 'B' THEN 'Weather'
            WHEN 'C' THEN 'National Air System'
            WHEN 'D' THEN 'Security'
            ELSE 'Unknown'
        END AS Cancellation_Reason,

        COUNT(*) AS Cancelled_Flights

    FROM flights
    WHERE Cancelled = 1
    AND Reporting_Airline IN ('AA', 'DL', 'UA')
    GROUP BY Reporting_Airline, Cancellation_Reason
)

SELECT *,
    ROUND(
        100.0 * Cancelled_Flights /
        SUM(Cancelled_Flights) OVER (
            PARTITION BY Reporting_Airline
        ), 2
    ) AS Cancellation_Share_Pct

FROM cancellation_summary
ORDER BY Reporting_Airline, Cancelled_Flights DESC;

-- Query 7: Top five disrupted routes per airline
WITH route_performance AS (
    SELECT
        Reporting_Airline,
        Origin || ' - ' || Dest AS Route,
        COUNT(*) AS Total_Flights,

        ROUND(100.0 * SUM(
            CASE WHEN Cancelled = 1
                OR Diverted = 1
                OR ArrDel15 = 1
            THEN 1 ELSE 0 END
        ) / COUNT(*), 2) AS Disruption_Rate_Pct

    FROM flights
    WHERE Reporting_Airline IN ('AA', 'DL', 'UA')
    GROUP BY Reporting_Airline, Origin, Dest
    HAVING COUNT(*) >= 100
),

ranked_routes AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY Reporting_Airline
            ORDER BY Disruption_Rate_Pct DESC
        ) AS Route_Rank
    FROM route_performance
)

SELECT *
FROM ranked_routes
WHERE Route_Rank <= 5
ORDER BY Reporting_Airline, Route_Rank;

-- Query 8: Airport-level operational performance
SELECT
    Origin AS Airport,
    OriginCityName AS City,
    COUNT(*) AS Total_Flights,

    ROUND(100.0 * SUM(Cancelled) / COUNT(*), 2)
        AS Cancellation_Rate_Pct,

    ROUND(100.0 * AVG(
        CASE
            WHEN Cancelled = 0 AND DepDelay IS NOT NULL
            THEN CASE WHEN DepDelay >= 15
                THEN 1.0 ELSE 0.0 END
        END
    ), 2) AS Departure_Delay_Rate_Pct

FROM flights
WHERE Reporting_Airline IN ('AA', 'DL', 'UA')
GROUP BY Origin, OriginCityName
HAVING COUNT(*) >= 500
ORDER BY Departure_Delay_Rate_Pct DESC
LIMIT 10;

-- Query 9: Departure time-slot performance
SELECT
    Reporting_Airline,
    DepTimeBlk AS Departure_Time_Slot,
    COUNT(*) AS Total_Flights,

    ROUND(100.0 * AVG(
        CASE
            WHEN Cancelled = 0 AND DepDelay IS NOT NULL
            THEN CASE WHEN DepDelay >= 15
                THEN 1.0 ELSE 0.0 END
        END
    ), 2) AS Departure_Delay_Rate_Pct

FROM flights
WHERE Reporting_Airline IN ('AA', 'DL', 'UA')
GROUP BY Reporting_Airline, DepTimeBlk
HAVING COUNT(*) >= 100
ORDER BY Reporting_Airline, DepTimeBlk;

-- Query 10: Arrival delay severity
SELECT
    Reporting_Airline,

    CASE
        WHEN ArrDelay < 15 THEN 'On Time'
        WHEN ArrDelay < 60 THEN '15-59 Minutes'
        WHEN ArrDelay < 120 THEN '60-119 Minutes'
        ELSE '120+ Minutes'
    END AS Delay_Severity,

    COUNT(*) AS Total_Flights

FROM flights
WHERE Reporting_Airline IN ('AA', 'DL', 'UA')
    AND Cancelled = 0
    AND Diverted = 0
    AND ArrDelay IS NOT NULL

GROUP BY Reporting_Airline, Delay_Severity
ORDER BY Reporting_Airline, Total_Flights DESC;

-- Query 11: Normalised delay performance
SELECT
    Reporting_Airline,
    COUNT(*) AS Total_Flights,

    ROUND(100.0 * SUM(CarrierDelay) / COUNT(*), 2)
        AS Carrier_Delay_Per_100_Flights,

    ROUND(100.0 * SUM(WeatherDelay) / COUNT(*), 2)
        AS Weather_Delay_Per_100_Flights,

    ROUND(100.0 * SUM(NASDelay) / COUNT(*), 2)
        AS NAS_Delay_Per_100_Flights,

    ROUND(100.0 * SUM(LateAircraftDelay) / COUNT(*), 2)
        AS Late_Aircraft_Delay_Per_100_Flights

FROM flights
WHERE Reporting_Airline IN ('AA', 'DL', 'UA')
GROUP BY Reporting_Airline;

-- Query 12: Performance gap against benchmark
WITH benchmark AS (
    SELECT
        100.0 * AVG(
            CASE WHEN Cancelled = 0 AND Diverted = 0
            AND ArrDel15 IN (0, 1)
            THEN 1.0 - ArrDel15 END
        ) AS Benchmark_Rate
    FROM flights
),

airline_kpi AS (
    SELECT
        Reporting_Airline,
        100.0 * AVG(
            CASE WHEN Cancelled = 0 AND Diverted = 0
            AND ArrDel15 IN (0, 1)
            THEN 1.0 - ArrDel15 END
        ) AS On_Time_Rate
    FROM flights
    WHERE Reporting_Airline IN ('AA', 'DL', 'UA')
    GROUP BY Reporting_Airline
)

SELECT
    Reporting_Airline,
    ROUND(On_Time_Rate, 2) AS Airline_On_Time_Pct,
    ROUND(Benchmark_Rate, 2) AS Benchmark_Pct,

    ROUND(On_Time_Rate - Benchmark_Rate, 2)
        AS Performance_Gap_PP

FROM airline_kpi
CROSS JOIN benchmark
ORDER BY Performance_Gap_PP DESC;

-- Query 13: Baseline for improvement scenarios
SELECT
    Reporting_Airline,
    COUNT(*) AS Total_Flights,

    SUM(Cancelled) AS Total_Cancellations,

    SUM(CASE WHEN Cancelled = 1
        AND CancellationCode = 'A'
        THEN 1 ELSE 0 END)
        AS Carrier_Related_Cancellations,

    SUM(CarrierDelay) AS Carrier_Delay_Minutes

FROM flights
WHERE Reporting_Airline IN ('AA', 'DL', 'UA')
GROUP BY Reporting_Airline;