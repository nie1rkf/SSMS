DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '2/15/2015'
SET	@PARM_STOP	= '2/21/2015'

SELECT	WOH.No_ AS WO_No
		, WOH.Status
		, WOH.[Primary Unit No_]
		, WOH.[Service Start Date]
		, WOH.[Service End Date]
		, CON.[Company No_] AS ORG2_ID
		, CON.[Company Name] AS ORG2_NAME
		, CON.[set_code]
		, CON.No_ AS ORG9_ID
		, CON.[Name] AS ORG9_NAME
		, H.LAST_TEST_DATE
		, COMM.comment
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_ 
	INNER JOIN dbo.[Examinetics$Contact] CON ON CON.[No_] = WOH.[Customer No_]
	LEFT JOIN dbo.[Examinetics$Work Order Comment] COMM ON COMM.[Document No_] = WOH.No_
								AND COMM.inactive = 0 
								AND COMM.code IN ('IT','IT_TECH')
	LEFT JOIN 
		(
			SELECT	ORG9_ID
					, MAX(TEST_DATE) AS LAST_TEST_DATE
			FROM DATAPIPE_PROD.dbo.HEARING
			GROUP BY ORG9_ID
			-- HAVING (MAX(TEST_DATE) < DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0) OR MAX(TEST_DATE) IS NULL)
		) H ON H.ORG9_ID = WOH.[Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS 
WHERE CON.[Company No_] NOT IN ('102457', '100500', '110390', '100392')
	AND WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP 
	AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
	AND WOH.service_type IN ('AUDIO','MMP','XRAY') 
ORDER BY WOH.[Primary Unit No_]
		, WOH.[Service Start Date]