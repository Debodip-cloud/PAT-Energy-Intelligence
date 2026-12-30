USE PAT_EnergyDW;
GO

-- 1. Combined half-hour electricity demand

CREATE OR ALTER VIEW dbo.vw_HalfHourDemandTotal
AS
SELECT
    ReadingDateTime,
    CalendarDate,
    TimeKey,

    SUM(ActiveHouseholds) AS ActiveHouseholds,

    SUM(TotalConsumptionKWh) AS TotalConsumptionKWh,

    SUM(ObservedDemandKW) AS ObservedDemandKW,

    SUM(TotalConsumptionKWh) /
        NULLIF(SUM(ActiveHouseholds), 0)
        AS AverageHouseholdKWh

FROM dbo.FactHalfHourDemand

GROUP BY
    ReadingDateTime,
    CalendarDate,
    TimeKey;
GO

-- 2. Daily electricity demand

CREATE OR ALTER VIEW dbo.vw_DailyDemand
AS
SELECT
    CalendarDate,

    SUM(TotalConsumptionKWh)
        AS TotalConsumptionKWh,

    SUM(TotalConsumptionKWh) / 1000.0
        AS TotalConsumptionMWh,

    MAX(ObservedDemandKW)
        AS PeakDemandKW,

    AVG(ObservedDemandKW)
        AS AverageDemandKW,

    AVG(CAST(ActiveHouseholds AS FLOAT))
        AS AverageActiveHouseholds,

    SUM(CAST(ActiveHouseholds AS BIGINT))
        AS TotalReadings,

    COUNT(*) AS ObservedIntervals

FROM dbo.vw_HalfHourDemandTotal

GROUP BY CalendarDate;
GO

-- 3. Monthly electricity demand

CREATE OR ALTER VIEW dbo.vw_MonthlyDemand
AS
SELECT
    YEAR(CalendarDate) AS CalendarYear,
    MONTH(CalendarDate) AS MonthNumber,

    DATEFROMPARTS(
        YEAR(CalendarDate),
        MONTH(CalendarDate),
        1
    ) AS MonthStart,

    SUM(TotalConsumptionMWh)
        AS TotalConsumptionMWh,

    MAX(PeakDemandKW)
        AS PeakDemandKW,

    AVG(TotalConsumptionMWh)
        AS AverageDailyConsumptionMWh,

    SUM(TotalConsumptionKWh) /
        NULLIF(SUM(TotalReadings), 0)
        AS AverageHouseholdHalfHourKWh,

    COUNT(*) AS ObservedDays

FROM dbo.vw_DailyDemand

GROUP BY
    YEAR(CalendarDate),
    MONTH(CalendarDate);
GO

-- 4. Household consumption summary

CREATE OR ALTER VIEW dbo.vw_HouseholdSummary
AS
SELECT
    h.HouseholdKey,
    h.HouseholdID,
    p.TariffPlanName,

    COUNT(*) AS ObservedDays,

    SUM(CASE
        WHEN f.ReadingCount = 48 THEN 1
        ELSE 0
    END) AS Complete48SlotDays,

    SUM(CAST(f.ReadingCount AS BIGINT))
        AS TotalReadings,

    SUM(f.TotalConsumptionKWh)
        AS TotalConsumptionKWh,

    AVG(CASE
        WHEN f.ReadingCount = 48
        THEN f.TotalConsumptionKWh
    END) AS AverageCompleteDayKWh,

    MAX(f.PeakObservedKW)
        AS PeakObservedKW,

    SUM(f.EstimatedCostGBP)
        AS Estimated2013CostGBP

FROM dbo.FactDailyHousehold f

JOIN dbo.DimHousehold h
    ON f.HouseholdKey = h.HouseholdKey

JOIN dbo.DimTariffPlan p
    ON f.TariffPlanKey = p.TariffPlanKey

GROUP BY
    h.HouseholdKey,
    h.HouseholdID,
    p.TariffPlanName;
GO

-- 5. Dynamic tariff intelligence for 2013

CREATE OR ALTER VIEW dbo.vw_TariffBand2013
AS
SELECT
    p.TariffPlanName,
    b.TariffBand,

    SUM(CAST(f.ActiveHouseholds AS BIGINT))
        AS HouseholdReadings,

    SUM(f.TotalConsumptionKWh)
        AS TotalConsumptionKWh,

    SUM(f.TotalConsumptionKWh) /
        NULLIF(SUM(f.ActiveHouseholds), 0)
        AS AverageHouseholdHalfHourKWh,

    SUM(f.EstimatedCostGBP)
        AS EstimatedCostGBP,

    SUM(CAST(f.PricedReadingCount AS BIGINT))
        AS PricedReadings

FROM dbo.FactHalfHourDemand f

JOIN dbo.DimTariffPlan p
    ON f.TariffPlanKey = p.TariffPlanKey

JOIN dbo.DimTariffBand b
    ON f.TariffBandKey = b.TariffBandKey

WHERE f.CalendarDate >= '2013-01-01'
  AND f.CalendarDate < '2014-01-01'

GROUP BY
    p.TariffPlanName,
    b.TariffBand;
GO