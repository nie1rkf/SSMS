
DECLARE @VAR_WO_No			VARCHAR(20)
DECLARE @VAR_Line_No		INT
DECLARE @VAR_Customer_No	VARCHAR(20)
DECLARE @VAR_Customer_Name	VARCHAR(50)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP (WO_No	VARCHAR(20))

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_DONT_PROCESS'))
DROP TABLE #TBL_DONT_PROCESS;

CREATE TABLE #TBL_DONT_PROCESS (WO_No	VARCHAR(20))

INSERT INTO #TBL_TEMP
VALUES ('470042')

INSERT INTO #TBL_DONT_PROCESS
	SELECT	[Work Order No_] AS WO_No
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
	WHERE Type = 'Test'
		AND No_ = '1751'
		AND [Work Order No_] IN (SELECT WO_No COLLATE Latin1_General_100_CI_AS FROM #TBL_TEMP)

--SELECT * FROM #TBL_DONT_PROCESS

DECLARE Cursor_WOL cursor FOR
	SELECT DISTINCT WOH.No_ as WO_No
			, (SELECT COALESCE(MAX([Line No_]), 0) FROM EXM_NAVISION.[dbo].[Examinetics$Work Order Line] WHERE [Work Order No_] = WOH.No_) + 10000 AS Line_No
			, WOH.[Customer No_] AS [Customer No_]
			, WOH.[Customer Name] AS [Customer Name]
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL
		inner join EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH on woh.No_ = WOL.[Work Order No_]
	WHERE WOH.No_ IN (SELECT WO_No COLLATE Latin1_General_100_CI_AS FROM #TBL_TEMP)
		AND WOH.No_ NOT IN (SELECT WO_No COLLATE Latin1_General_100_CI_AS FROM #TBL_DONT_PROCESS)

	OPEN Cursor_WOL
	FETCH NEXT
	FROM Cursor_WOL
	INTO @VAR_WO_No, @VAR_Line_No, @VAR_Customer_No, @VAR_Customer_Name

		-- Loop until no more records fetched
	WHILE (@@FETCH_STATUS <> -1)
	BEGIN
		INSERT INTO EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
					([Work Order No_], [Line No_], [Type], [No_], [Shift Code], [Quantity], [Unit of Measure], [Price], [Amount], [Service Order No_], [Service Order Line], [Customer No_]
					, [Customer Name], [No_ Sold], [No_ Scheduled], [No_ Serviced], [Description], [Billing Option], [No_ Completed], [Shift Date], [Date Completed], [Invoice No_]
					, [No_ Invoiced], [flowrate], [department_code], [gl_account_no], [division_code], [invoice_description], [check_price], [invoice_ready], [no_received], [received_date], [dcp_override])
			SELECT	@VAR_WO_No						AS [Work Order No_]
					, @VAR_Line_No					AS [Line No_]
					, 'Test'						AS [Type]
					, '1751'						AS [No_]
					, '' 							AS [Shift Code]
					, 0  							AS [Quantity]	
					, '' 							AS [Unit of Measure]
					, 0								AS [Price]
					, 0								AS [Amount]
					, ''							AS [Service Order No_]
					, 0								AS [Service Order Line]
					, @VAR_Customer_No					AS [Customer No_]
					, CONVERT(VARCHAR(30), @VAR_Customer_Name) AS [Customer Name]
					, 0								AS [No_ Sold]
					, 1								AS [No_ Scheduled]
					, 1								AS [No_ Serviced]
					, 'Data: Data Processed w/o Paperwork'	AS [Description]
					, 'NON-BILLABLE'				AS [Billing Option]
					, 1								AS [No_ Completed]
					, '1753-01-01 00:00:00.000'		AS [Shift Date]
					, '1753-01-01 00:00:00.000'		AS [Date Completed]
					, ''							AS [Invoice No_]
					, 0								AS [No_ Invoiced]
					, ''							AS [flowrate]
					, '550'							AS [department_code]
					, '4100'						AS [gl_account_no]
					, '50'							AS [division_code]
					, 0								AS [invoice_description]
					, 1								AS [check_price]
					, 1								AS [invoice_ready]
					, 0								AS [no_received]
					, '1753-01-01 00:00:00.000'		AS [received_date]
					, 0								AS [dcp_override]

	FETCH NEXT
	FROM Cursor_WOL
	INTO @VAR_WO_No, @VAR_Line_No, @VAR_Customer_No, @VAR_Customer_Name
END

-- Release cursor
CLOSE Cursor_WOL
DEALLOCATE Cursor_WOL

SELECT	WOH.No_ AS WO_No
		, WOH.service_type AS Service_Type
		, S.WO_Status
		, WOH.[Account Administrator] AS CSC
		, S.Service_Date
		, WOH.[Customer No_] AS Customer_No
		, WOH.[Customer Name] AS Customer_Name
		, COALESCE(B.CT, 0) AS BATCH_CT
		, LEFT(STUFF((	SELECT DISTINCT ', ' + LTRIM(RTRIM(Description))
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
					WHERE [Work Order No_] = WOH.No_
						AND Type IN ('PANEL', 'TEST')
						AND No_ NOT IN ('1750', '1751')
					FOR XML PATH('')),1,1,''), 30) AS Test_List
		, STUFF((	SELECT DISTINCT ', ' + No_
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
					WHERE [Work Order No_] = WOH.No_
						AND Type = 2
					FOR XML PATH('')),1,1,'') AS Unit
		, STUFF((	SELECT DISTINCT ', ' + Description
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
					WHERE [Work Order No_] = WOH.No_
						AND Type = 1
					FOR XML PATH('')),1,1,'') AS OHS_Name
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'Test'
																AND WOL.No_ IN ('1750', '1751')
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, COUNT(*) AS CT
			FROM dbo.BATCH
			GROUP BY WO_No
		) B ON B.WO_No = WOL.[Work Order No_] COLLATE Latin1_General_100_CI_AS
WHERE WOH.[Service Start Date] BETWEEN '1/1/2019' AND GETDATE()
	--and WOH.No_ = '499447'
	AND WOH.service_type = 'AUDIO'
	AND S.WO_Status NOT IN ('CLOSED')
ORDER BY S.Service_Date


SELECT DISTINCT ', ' + LTRIM(RTRIM(Description))
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
					WHERE [Work Order No_] = '385977'
						AND Type IN ('PANEL', 'TEST')
						AND No_ NOT IN ('1750', '1751')