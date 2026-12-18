
DECLARE	@PARM_WO	VARCHAR(20)
DECLARE @PARM_Role	VARCHAR(20)

SET @PARM_WO	= '616122'
SET @PARM_Role	= 'all'

SELECT	WOH.No_		AS WO_No
		, WOC.Code	AS Role
		, WOH.[Customer No_]	AS WO_Customer_No
		, WOH.[Customer Name]	AS WO_Customer_Name
		, WOC.Comment 
		, NULLIF(CONVERT(VARCHAR(10), WOC.Date, 101), '1/1/1753') AS [Date]
		, REPLACE(WOC.Creator, 'TPA\', '') AS Creator
		, WOC.Format
FROM dbo.[Examinetics$Work Order Comment] WOC
	INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = WOC.[Document No_]
WHERE WOH.No_ = @PARM_WO
	AND Inactive = 0
	AND (('OHS' IN (@PARM_Role) AND WOC.Code IN ('ALL', 'OHS', 'SSER', 'DATA_PROCESSING')) OR WOC.Code IN (@PARM_Role) OR 'ALL' IN (@PARM_Role))
ORDER BY WOC.Code
		, [Date]

