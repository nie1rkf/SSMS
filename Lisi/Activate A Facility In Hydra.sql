--=================================================================================================================
-- A job runs at 5 mins and 35 mins after the hour.  It syncs the contact information from Navision and Hydra
-- Any changes you make in Hydra but not in Navsion will revert back to Navision after the job runs
--=================================================================================================================

DECLARE @PARM_FACILITYID	VARCHAR(12)
SET @PARM_FACILITYID = '100000'	-- Insert ORG9_ID here

SELECT * FROM dbo.EXM_ORGINFO WHERE ORG_ID = @PARM_FACILITYID

BEGIN TRANSACTION

	UPDATE dbo.EXM_ORGINFO
	SET INACTIVE = 0
	WHERE ORG_ID = @PARM_FACILITYID

	SELECT * FROM dbo.EXM_ORGINFO WHERE ORG_ID = @PARM_FACILITYID

--	COMMIT
--	ROLLBACK
