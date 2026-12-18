-- You receive the merge error
--exec dbo.EXM_EMPLOYEE_MERGE_v2 '19056941', '17379455'
exec dbo.EXM_EMPLOYEE_MERGE_v2 '19211863', '16111880'

-- See if XID (SECOND_ID) exists in the OnClear_Prod.dbo.PERSONNEL_clone table
SELECT *
FROM OnClear_Prod.dbo.PERSONNEL_clone
WHERE SECOND_ID = '19211863'

DECLARE @VAR_SOURCE_EMPLOYEE_ID	VARCHAR(25)
DECLARE @VAR_DEST_EMPLOYEE_ID	VARCHAR(25)
SET @VAR_SOURCE_EMPLOYEE_ID	= '19211863'
SET @VAR_DEST_EMPLOYEE_ID	= '16111880'

-- If it does, run this stored procedure.  
--You will get an error . . still . . . but go to the next step
EXEC OnClear_Prod.dbo.up_EXM_Update_PID_MERGE @VAR_SOURCE_EMPLOYEE_ID, @VAR_DEST_EMPLOYEE_ID

-- Update the SECOND_ID in the OnClear_Prod.dbo.PERSONNEL_clone to the new SECOND_ID
UPDATE OnClear_Prod.dbo.PERSONNEL_clone
SET SECOND_ID = @VAR_DEST_EMPLOYEE_ID
WHERE SECOND_ID = @VAR_SOURCE_EMPLOYEE_ID

-- Re-execute the merge
--exec dbo.EXM_EMPLOYEE_MERGE_v2 '19056941', '17379455'
exec dbo.EXM_EMPLOYEE_MERGE_v2  @VAR_SOURCE_EMPLOYEE_ID, @VAR_DEST_EMPLOYEE_ID