/*
    Queue American Airlines (ORG2 164579) Auto-Link New Personnel matches for merge approval.
    Writes what a Quick Review Yes writes: one Merge decision and one Queued
    DeDup_Merge_Queue row per pair. NOTHING MERGES until someone with DeDup.Merge
    approves the rows on the Merge Queue screen. The Worker then runs them.

    Server: MERCATOR.TPA.healtheval.com\ALPHA   Database: EXM_Deduplication

    Run with @Commit = 0 first (writes, shows counts, rolls back), then with @Commit = 1.
*/
USE EXM_Deduplication;
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @Commit     bit          = 1;                               -- 1 to keep the rows
DECLARE @QueuedBy   varchar(100) = 'randy.frain@examinetics.com';   -- recorded as the reviewer
DECLARE @Org2       varchar(20)  = '110390';

IF OBJECT_ID('tempdb..#pairs') IS NOT NULL DROP TABLE #pairs;

SELECT DISTINCT
       m.Match_Employee_ID AS AnchorXid,   -- existing record, survives
       m.Employee_ID       AS TargetXid,   -- new copy, merged away
       m.Numeric_Score, m.Disposition, m.Facility_Size, m.Signals,
       n.Org2_ID, n.Org9_ID

       --, p.SECOND_ID
       --, mp.SECOND_ID
       --, n.Review_Outcome
INTO #pairs
FROM dbo.DeDup_New_Personnel n
JOIN dbo.DeDup_New_Personnel_Matches m ON m.Employee_ID = n.Employee_ID
JOIN DataPipe_PROD.dbo.PERSONNEL p  ON p.EMPLOYEE_ID  = n.Employee_ID
JOIN DataPipe_PROD.dbo.PERSONNEL mp ON mp.EMPLOYEE_ID = m.Match_Employee_ID
WHERE 1=1
  --and n.Org2_ID = @Org2
    AND n.Review_Outcome IS NULL
    AND m.Disposition = 'AutoLink'
    --AND (p.SECOND_ID = mp.SECOND_ID OR (p.SECOND_ID IS NULL AND mp.SECOND_ID IS NULL))
    AND LEN(m.Match_Employee_ID) = LEN(m.Employee_ID)
    AND m.Match_Employee_ID < m.Employee_ID
    --and (m.Match_Employee_ID = '24588889' or m.Employee_ID = '24588889')
    AND NOT EXISTS (SELECT 1 FROM dbo.DeDup_Review_Decisions d
                   WHERE d.Superseded_At IS NULL
                     AND d.Employee_ID_1 = m.Match_Employee_ID AND d.Employee_ID_2 = m.Employee_ID)
    AND NOT EXISTS (SELECT 1 FROM DataPipe_PROD.dbo.EXM_EMPLOYEE_DO_NOT_MERGE dnm
                   WHERE dnm.DELETED = 0
                     AND ((dnm.EMPLOYEE_ID_1 = m.Match_Employee_ID AND dnm.EMPLOYEE_ID_2 = m.Employee_ID)
                       OR (dnm.EMPLOYEE_ID_1 = m.Employee_ID AND dnm.EMPLOYEE_ID_2 = m.Match_Employee_ID)));


-- One survivor per new person: its OLDEST match. Two queue rows merging one record into two
-- survivors would be refused at approval as a group conflict.
DELETE p
FROM #pairs p
WHERE EXISTS (SELECT 1 FROM #pairs o WHERE o.TargetXid = p.TargetXid AND o.AnchorXid < p.AnchorXid);

-- PREVIEW
SELECT COUNT(*) AS pairs, COUNT(DISTINCT TargetXid) AS new_people FROM #pairs;
SELECT TOP (20) * FROM #pairs ORDER BY TargetXid;

BEGIN TRANSACTION;

DECLARE @decisions TABLE (Review_Decision_Id bigint, AnchorXid varchar(25), TargetXid varchar(25));

INSERT INTO dbo.DeDup_Review_Decisions
    (Employee_ID_1, Employee_ID_2, Anchor_Xid, Decision,
     Engine_Score, Engine_Disposition, Engine_Signals, Facility_Size,
     Org2_ID, Org9_ID, Note, Decided_By_Upn, Decided_By_Oid, Source)
OUTPUT INSERTED.Review_Decision_Id, INSERTED.Anchor_Xid, INSERTED.Employee_ID_2 INTO @decisions
SELECT AnchorXid, TargetXid, AnchorXid, 'Merge',
       Numeric_Score, Disposition, LEFT(Signals, 1000), Facility_Size,
       Org2_ID, Org9_ID,
       N'AA feed duplicate (up_EXMCDF_DataImport_AmericanAirlines), queued from New Personnel by script',
       @QueuedBy, NULL, 'NewPersonnel'
FROM #pairs;

INSERT INTO dbo.DeDup_Merge_Queue
    (Review_Decision_Id, Anchor_Xid, Target_Xid, Queued_By_Upn, Event_Id, Correlation_Id, Field_Decisions_Json)
SELECT d.Review_Decision_Id, d.AnchorXid, d.TargetXid, @QueuedBy, NEWID(), 'aa-feed-dup-script', NULL
FROM @decisions d;

-- The New Personnel page shows these people as answered.
UPDATE n
SET Review_Outcome = 'ExistingProfile',
    Review_Note    = N'Queued for merge by script (AA feed duplicate)',
    Reviewed_By    = @QueuedBy,
    Reviewed_At    = SYSUTCDATETIME()
FROM dbo.DeDup_New_Personnel n
WHERE n.Employee_ID IN (SELECT TargetXid FROM #pairs);

SELECT (SELECT COUNT(*) FROM @decisions) AS decisions_written,
       (SELECT COUNT(*) FROM dbo.DeDup_Merge_Queue q JOIN @decisions d ON d.Review_Decision_Id = q.Review_Decision_Id) AS queued;

IF @Commit = 1 COMMIT TRANSACTION; ELSE ROLLBACK TRANSACTION;
SELECT CASE WHEN @Commit = 1 THEN 'COMMITTED' ELSE 'ROLLED BACK (dry run)' END AS result;


delete from dbo.DeDup_New_Personnel_Matches where Employee_ID = '24599453'