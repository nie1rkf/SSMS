/*
    Merge queue monitor. Read-only.
    Server: MERCATOR.TPA.healtheval.com\ALPHA   Database: EXM_Deduplication
    Queue times are stored in UTC; shown here in US Central (the server clock's offset).
*/
USE EXM_Deduplication;
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  -- never block the Worker

DECLARE @Org2          varchar(20) = NULL;   -- e.g. '104038' for one company, NULL for all
DECLARE @SinceHrs      int         = 24;     -- window for "merged / failed recently"
DECLARE @CentralOffset int = DATEDIFF(minute, SYSUTCDATETIME(), SYSDATETIME());  -- server clock is US Central
/*
-- 1. Where everything stands
SELECT q.Status,
       COUNT(*) AS Entries,
       DATEADD(minute, @CentralOffset, MIN(q.Queued_At)) AS OldestQueued,
       DATEADD(minute, @CentralOffset, MAX(COALESCE(q.Processed_At, q.Approved_At, q.Queued_At))) AS LastActivity
FROM dbo.DeDup_Merge_Queue q
JOIN dbo.DeDup_Review_Decisions d ON d.Review_Decision_Id = q.Review_Decision_Id
WHERE @Org2 IS NULL OR d.Org2_ID = @Org2
GROUP BY q.Status
ORDER BY CASE q.Status WHEN 'Merging' THEN 1 WHEN 'Approved' THEN 2 WHEN 'Failed' THEN 3
                       WHEN 'Queued' THEN 4 WHEN 'Merged' THEN 5 ELSE 6 END;

-- 2. Health: the numbers that mean something is wrong
SELECT
    SUM(CASE WHEN q.Status = 'Approved' AND q.Approved_At < DATEADD(minute, -15, SYSUTCDATETIME()) THEN 1 ELSE 0 END)
        AS ApprovedOver15Min,      -- climbing = Worker merge loop off or failing
    SUM(CASE WHEN q.Status = 'Merging' AND q.Claimed_At < DATEADD(minute, -10, SYSUTCDATETIME()) THEN 1 ELSE 0 END)
        AS MergingOver10Min,       -- a claim older than 10 min may be re-claimed
    SUM(CASE WHEN q.Status = 'Merging' AND q.Claimed_At < DATEADD(hour, -1, SYSUTCDATETIME()) THEN 1 ELSE 0 END)
        AS StuckOver1Hour,         -- the Merge Statistics "Stuck" tile
    SUM(CASE WHEN q.Status = 'Merged' AND q.Processed_At >= DATEADD(hour, -@SinceHrs, SYSUTCDATETIME()) THEN 1 ELSE 0 END)
        AS MergedRecently,
    SUM(CASE WHEN q.Status = 'Failed' AND q.Processed_At >= DATEADD(hour, -@SinceHrs, SYSUTCDATETIME()) THEN 1 ELSE 0 END)
        AS FailedRecently
FROM dbo.DeDup_Merge_Queue q
JOIN dbo.DeDup_Review_Decisions d ON d.Review_Decision_Id = q.Review_Decision_Id
WHERE @Org2 IS NULL OR d.Org2_ID = @Org2;

-- 3. Merges per hour (is the Worker keeping pace?)
SELECT DATEADD(hour, DATEDIFF(hour, 0, DATEADD(minute, @CentralOffset, q.Processed_At)), 0) AS HourCentral,
       SUM(CASE WHEN q.Status = 'Merged' THEN 1 ELSE 0 END) AS Merged,
       SUM(CASE WHEN q.Status = 'Failed' THEN 1 ELSE 0 END) AS Failed
FROM dbo.DeDup_Merge_Queue q
JOIN dbo.DeDup_Review_Decisions d ON d.Review_Decision_Id = q.Review_Decision_Id
WHERE q.Processed_At >= DATEADD(hour, -@SinceHrs, SYSUTCDATETIME())
  AND q.Status IN ('Merged', 'Failed')
  AND (@Org2 IS NULL OR d.Org2_ID = @Org2)
GROUP BY DATEADD(hour, DATEDIFF(hour, 0, DATEADD(minute, @CentralOffset, q.Processed_At)), 0)
ORDER BY HourCentral DESC;
*/

DECLARE @PARM_XID   VARCHAR(25)
--SET @PARM_XID = '24627082'

-- 4. Everything open or in flight, most urgent first
SELECT q.Merge_Queue_Id                                     AS Entry
       , q.Status
       , d.Org2_ID                                             AS Company
       , q.Anchor_Xid                                          AS Survivor
       , q.Target_Xid                                          AS MergedAway
       , CASE WHEN pa.EMPLOYEE_ID IS NULL THEN 'GONE' ELSE 'yes' END AS SurvivorInPersonnel
       , CASE WHEN pt.EMPLOYEE_ID IS NULL THEN 'GONE' ELSE 'yes' END AS MergedAwayInPersonnel
       , d.Source
       , d.Engine_Disposition                                  AS Disposition
       , d.Engine_Score                                        AS Score
       , q.Queued_By_Upn                                       AS QueuedBy
       , q.Approved_By_Upn                                     AS ApprovedBy
       , DATEADD(minute, @CentralOffset, q.Queued_At)          AS QueuedCentral
       , DATEADD(minute, @CentralOffset, q.Approved_At)        AS ApprovedCentral
       , DATEADD(minute, @CentralOffset, q.Claimed_At)         AS ClaimedCentral
       , DATEDIFF(minute, COALESCE(q.Claimed_At, q.Approved_At, q.Queued_At), SYSUTCDATETIME()) AS MinutesInStatus
       , q.Attempts
       , LEFT(q.Last_Error, 300)                               AS LastError
       , CASE   WHEN q.Status = 'Approved' AND d.Source = 'AutoLink' AND EXISTS (SELECT 1 FROM dbo.DeDup_Calibration_Campaigns WHERE Closed_At IS NULL) THEN 'AutoLink paused: calibration campaign open'
                WHEN q.Status = 'Approved' AND d.Source = 'AutoLink' THEN 'AutoLink: check DeDupApi:AutoLink:Allowed'
                WHEN q.Status = 'Approved' AND q.Claimed_At IS NOT NULL AND q.Claimed_At >= DATEADD(minute, -35, SYSUTCDATETIME()) THEN 'CDF wait until ' + CONVERT(varchar(16), DATEADD(minute, @CentralOffset + 35, q.Claimed_At), 120)
                WHEN q.Status = 'Approved' THEN 'claimable now: loop off, merging disabled, or still in the backlog'
       END AS WhyWaiting

FROM dbo.DeDup_Merge_Queue q
JOIN dbo.DeDup_Review_Decisions d ON d.Review_Decision_Id = q.Review_Decision_Id
LEFT JOIN DataPipe_PROD.dbo.PERSONNEL pa ON pa.EMPLOYEE_ID = q.Anchor_Xid
LEFT JOIN DataPipe_PROD.dbo.PERSONNEL pt ON pt.EMPLOYEE_ID = q.Target_Xid
WHERE 1=1
   AND q.Status IN ('Queued', 'Approved', 'Merging', 'Failed', 'Held')
  AND (@Org2 IS NULL OR d.Org2_ID = @Org2)
  and ((q.Target_Xid = @PARM_XID OR q.Anchor_Xid  = @PARM_XID) or @PARM_XID IS NULL)
  --and q.Merge_Queue_Id in (1338, 1312)
  and CASE WHEN pt.EMPLOYEE_ID IS NULL THEN 'GONE' ELSE 'yes' END <>  'GONE'
  and CASE WHEN pa.EMPLOYEE_ID IS NULL THEN 'GONE' ELSE 'yes' END <> 'GONE'
ORDER BY convert(int, q.Merge_Queue_Id ) desc


-- 5. Finished in the last @SinceHrs hours, newest first
SELECT q.Merge_Queue_Id AS Entry, q.Status, d.Org2_ID AS Company,
       q.Anchor_Xid AS Survivor, q.Target_Xid AS MergedAway,
       q.Approved_By_Upn AS ApprovedBy,
       DATEADD(minute, @CentralOffset, COALESCE(q.Processed_At, q.Cancelled_At)) AS FinishedCentral,
       q.DeDup_Merge_Audit_Id AS AuditId,
       COALESCE(q.Cancel_Reason, LEFT(q.Last_Error, 300)) AS Reason
FROM dbo.DeDup_Merge_Queue q
JOIN dbo.DeDup_Review_Decisions d ON d.Review_Decision_Id = q.Review_Decision_Id
WHERE 1=1
    and COALESCE(q.Processed_At, q.Cancelled_At) >= DATEADD(hour, -@SinceHrs, SYSUTCDATETIME())
  --AND q.Status IN ('Merged', 'Failed', 'Cancelled')
  AND (@Org2 IS NULL OR d.Org2_ID = @Org2)
  and ((q.Target_Xid = @PARM_XID OR q.Anchor_Xid  = @PARM_XID) or @PARM_XID IS NULL)
  --and q.Merge_Queue_Id in (1338, 1312)
  AND convert(datetime, convert(date, DATEADD(minute, @CentralOffset, COALESCE(q.Processed_At, q.Cancelled_At)))) = convert(datetime, convert(date, getdate()))
  --and q.Approved_By_Upn = 'Ingrid.Sinclair@examinetics.com'
ORDER BY convert(int, q.Merge_Queue_Id) DESC;



-- FindAPerson 

--BEGIN TRAN;
--UPDATE d SET Source = 'FindAPerson'
--FROM dbo.DeDup_Review_Decisions d
--    JOIN dbo.DeDup_Merge_Queue q ON q.Review_Decision_Id = d.Review_Decision_Id
--WHERE d.Source = 'NewPersonnel' 
--    AND q.Status IN ('Queued','Approved');
--SELECT @@ROWCOUNT;   -- expect about 44 (plus any still Queued)
--COMMIT
--;  or ROLLBACK;

