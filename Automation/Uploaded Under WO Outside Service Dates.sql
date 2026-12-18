DECLARE @GraceDays int = 1, @From date = '2026-01-01', @To date = '2026-12-31';

WITH wo AS (
    SELECT [No_] AS WO_No, [Status], [Customer No_], [Customer Name],
           [Service State], [Primary Unit No_],
           CAST([Service Start Date] AS date) AS SvcStart,
           CAST(CASE WHEN [Service End Date] < [Service Start Date]
                     THEN [Service Start Date] ELSE [Service End Date] END AS date) AS SvcEnd
    FROM [Examinetics$Work Order Header]
    WHERE [Service Start Date] > '1900-01-01'          -- drop 1,832 sentinel dates
),
t AS (
    SELECT b.WO_No, b.BATCH_ID, b.Company_No, b.Source_Detail,
           h.ORG9_ID, CAST(h.TEST_DATE AS date) AS TestDate,
           COUNT(*) AS Tests, COUNT(DISTINCT h.EMPLOYEE_ID) AS Emps
    FROM datapipe_prod.dbo.HEARING h
    JOIN datapipe_prod.dbo.BATCH b ON b.BATCH_ID = h.BATCH_ID
    WHERE b.WO_No IS NOT NULL AND b.WO_No <> ''
      AND ISNULL(b.Historical,0) = 0
      AND b.Source_Type = 'UNIT'                       -- mobile-unit collection only
      AND b.Hearing_Name_Importer IS NOT NULL          -- machine upload, not keyed backfill
      AND h.TEST_DATE > '1900-01-01'
		and b.MOD_USR_NAME <> 'FACILITY COPY'
		and h.ORG2_ID <> '100001'
    GROUP BY b.WO_No, b.BATCH_ID, b.Company_No, b.Source_Detail,
             h.ORG9_ID, CAST(h.TEST_DATE AS date)
)
SELECT t.WO_No, t.BATCH_ID, t.TestDate, wo.SvcStart, wo.SvcEnd,
       CASE WHEN t.TestDate > wo.SvcEnd THEN DATEDIFF(day, wo.SvcEnd, t.TestDate)
            ELSE -DATEDIFF(day, t.TestDate, wo.SvcStart) END AS DaysOutside,
       t.Tests, t.Emps, t.Company_No, t.ORG9_ID,
       t.Source_Detail AS BatchUnit, wo.[Primary Unit No_] AS WOUnit,
       CASE WHEN NULLIF(wo.[Primary Unit No_],'') IS NOT NULL AND t.Source_Detail LIKE 'UN%'
             AND t.Source_Detail <> wo.[Primary Unit No_] COLLATE DATABASE_DEFAULT
            THEN 'UNIT-MISMATCH' ELSE '' END AS UnitFlag,
       wo.[Customer No_] AS WOCust, wo.[Customer Name], wo.[Service State], wo.[Status]
FROM t
JOIN wo ON wo.WO_No COLLATE DATABASE_DEFAULT = t.WO_No COLLATE DATABASE_DEFAULT
WHERE t.TestDate BETWEEN @From AND @To
  AND (   t.TestDate < DATEADD(day, -@GraceDays, wo.SvcStart)
       OR t.TestDate > DATEADD(day,  @GraceDays, wo.SvcEnd) )
ORDER BY ABS(CASE WHEN t.TestDate > wo.SvcEnd THEN DATEDIFF(day, wo.SvcEnd, t.TestDate)
                  ELSE DATEDIFF(day, t.TestDate, wo.SvcStart) END) DESC;

select * from DataPipe_PROD.dbo.BATCH where WO_No = '738465'