--NOMISSINGUPLOAD

DECLARE @PARM_WO	VARCHAR(20)
SET @PARM_WO = '749262'
-- 708039 - Ryan


SELECT *
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment]
WHERE [Document No_] = @PARM_WO


UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
SET tech_assign_mgr_code = SYSTEM_USER
	, tech_assign_override = 1
	, tech_assign_reason_code = 'NOMISSINGUPLOAD'
WHERE No_ = @PARM_WO

SELECT	No_ AS WO_No
		, [Service Start Date]
		, [Service End Date]
		, tech_assign_mgr_code
		, tech_assign_override
		, tech_assign_reason_code
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header]
WHERE No_ = @PARM_WO


