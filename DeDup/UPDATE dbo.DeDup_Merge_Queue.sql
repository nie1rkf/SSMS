USE EXM_Deduplication;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @rejectedRows TABLE (Merge_Queue_Id BIGINT NOT NULL, Review_Decision_Id BIGINT NOT NULL);

-- 1. Cancel entry 1313, only if it is still open
UPDATE dbo.DeDup_Merge_Queue
SET Status           = 'Cancelled',
    Cancelled_By_Upn = 'rfrain@examinetics.com',
    Cancelled_At     = SYSUTCDATETIME(),
    Cancel_Reason    = N'Survivor 23838540 was deleted from PERSONNEL',
    Processed_At     = SYSUTCDATETIME()
OUTPUT inserted.Merge_Queue_Id, inserted.Review_Decision_Id INTO @rejectedRows
WHERE Merge_Queue_Id = 1313
  AND Status IN ('Queued', 'Approved', 'Failed');

-- 2. Supersede the decision that entry carried, as the screen does
UPDATE rd
SET Superseded_At     = SYSUTCDATETIME(),
    Superseded_By_Upn = 'rfrain@examinetics.com'
FROM dbo.DeDup_Review_Decisions rd
JOIN @rejectedRows c ON c.Review_Decision_Id = rd.Review_Decision_Id
WHERE rd.Superseded_At IS NULL;

SELECT * FROM @rejectedRows;   -- expect one row: 1313

COMMIT TRANSACTION;
