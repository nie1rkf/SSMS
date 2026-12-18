DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)	
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

SET @PARM_CLIENTID		= '110827'
SET @PARM_FACILITYID	=	'232951'
SET @PARM_START			= '1/1/2014'
SET @PARM_STOP			= '7/1/2014'

SELECT	C.[Company No_]						AS Company_No
		, C.[Company Name]					AS Company_Name
		, C.No_								AS Customer_No
		, C.Name							AS Customer_Name
		, CLR.QOrderID						AS Service_Order_No
		, WOH.No_							AS WO_No
		, WOH.[Service Start Date]			AS Service_Start_Date
		, WOH.[Service End Date]			AS Service_End_Date
		, CONVERT(INT, WOL.[No_ Scheduled]) AS No_Scheduled
		, CONVERT(INT, WOL.[No_ Serviced])	AS No_Serviced
		, CONVERT(INT, WOL.[No_ Completed]) AS No_Completed
		, CONVERT(INT, WOL.invoice_ready)	AS No_Invoice_Ready
		, WOL.[Invoice No_]					AS Invoice_No
		, CONVERT(INT, WOL.[No_ Invoiced])	AS No_Invoiced
		, CLR.CT							AS No_Clearances
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
	INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
	INNER JOIN
		(
			SELECT	B.WO_No
					, PQ.QOrderID
					, COUNT(Employee_ID) AS CT
			FROM DataPipe_PROD.dbo.EXM_Clearance C
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
				INNER JOIN 
					(
						SELECT	DISTINCT QOrderID
								, BatchID
						FROM OnClear_Prod.dbo.ParticipantQues 
					) PQ ON PQ.BatchID = B.BATCH_ID
			GROUP BY B.WO_No
					, PQ.QOrderID
		) CLR ON CLR.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
WHERE (C.[Company No_] = @PARM_CLIENTID OR (@PARM_CLIENTID IS NULL AND C.[Company No_] NOT IN ('100000')))
	AND (C.No_ = @PARM_FACILITYID OR @PARM_FACILITYID IS NULL)
	AND WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
	--AND WOL.Type = 'PANEL'
	--AND WOL.No_ = '00024'
	--	OR WOL.[Invoice No_] = '')
ORDER BY C.[Company No_]
		, C.No_
		, WOH.[Service End Date]
