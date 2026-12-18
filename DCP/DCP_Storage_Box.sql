DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '6/1/2016'
SET @PARM_STOP	= '7/16/2016'

SELECT	C.[Company No_]		AS Company_No
		, C.[Company Name]	AS Company_Name
		, C.No_				AS Faciility_No
		, C.Name			AS Facility_Name
		, WOH.No_			AS WO_No
		, S.Service_Date	AS Service_Date
		, WOH.storage_box	AS Storage_Box
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	AND WOH.storage_box <> ''
ORDER BY WO_No