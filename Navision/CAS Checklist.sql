DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '9/18/2016'
SET	@PARM_STOP	= '9/24/2016'

SELECT	WOH.[Primary Unit No_]	AS Unit
		, WOH.[Customer No_]	AS Customer_No
		, C.set_code			AS Set_Code
		, CO.CDT_ICode + '00' 
			+ RIGHT('0' + CONVERT(VARCHAR(2), MONTH(DATEADD(d, - DATEPART(dw, S.Service_Start_Date) + 1, CONVERT(DATE, S.Service_Start_Date)))), 2)
			+ RIGHT('0' + CONVERT(VARCHAR(2), DAY(DATEADD(d, - DATEPART(dw, S.Service_Start_Date) + 1, CONVERT(DATE, S.Service_Start_Date)))), 2)		AS ConInfo_DatabaseLink
		, CO.Name				AS Company_Name
		, C.City				AS Customer_City
		, C.County				AS Customer_State
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(DATEADD(d, - DATEPART(dw, S.Service_Start_Date) + 1, CONVERT(DATE, S.Service_Start_Date))) AS Period
		, CASE	WHEN S.Service_Start_Date = S.Service_End_Date 
				THEN CONVERT(VARCHAR(2), MONTH(S.Service_Start_Date)) + '/'
					+ RIGHT('0' + CONVERT(VARCHAR(2), DAY(S.Service_Start_Date)), 2)
				ELSE CONVERT(VARCHAR(2), MONTH(S.Service_Start_Date)) + '/'
						+ RIGHT('0' + CONVERT(VARCHAR(2), DAY( S.Service_Start_Date)), 2) + '-'
						+ CONVERT(VARCHAR(2), MONTH(S.Service_End_Date)) + '/'
						+ RIGHT('0' + CONVERT(VARCHAR(2), DAY(S.Service_End_Date)), 2) END AS Dates
		, STUFF(
						(	SELECT	DISTINCT ';' + Description
							FROM dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = WOH.No_
								AND Type = 1
							FOR XML PATH('')),1,1,''
						) AS Tech_List
		, NULLIF(COMM.comment, '') AS Comment
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_ 
	INNER JOIN dbo.[Examinetics$Contact] C ON C.[No_] = WOH.[Customer No_]
	INNER JOIN dbo.[Examinetics$Contact] CO ON CO.[No_] = C.[Company No_]
	LEFT JOIN EXAM_PROD.dbo.[Examinetics$Work Order Comment] COMM ON COMM.[Document No_] = WOH.No_
																AND COMM.inactive = 0 
																AND COMM.code IN ('IT','IT_TECH')
WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
	AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
	AND WOH.service_type IN ('AUDIO','MMP')
	AND C.[Company No_] NOT IN ('102457', '100500', '110390', '100392')
ORDER BY WOH.[Primary Unit No_]
