DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE @PARM_OHS		VARCHAR(20)
SET @PARM_PERIOD	= 'Period 3 2026'
SET @PARM_OHS		= '100555'

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_START		= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP		= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods		WHERE period_name = @PARM_PERIOD)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Period_No			INT
	, CAL_Date			DATETIME
	, OHS_ID			VARCHAR(20)
	, Tech				VARCHAR(100)
	, Res_StartTime		VARCHAR(5)
	, WO_Status			VARCHAR(20)
	, WO_Status_CLR		VARCHAR(20)
	, Res_PrimeUnit		VARCHAR(25)
	, YearOf			INT
	, MonthOf			INT
	, WeekOf			INT
	, DayOf				INT
	, WO_Link			VARCHAR(50)
	, Service_Type		VARCHAR(20)
	, Cell_Valid		INT
	, First_StartOfCellStr		VARCHAR(800)
	, WO_No				VARCHAR(20)
	, First_CellStr		VARCHAR(800)
	, Second_CellStr	VARCHAR(800)
	, StartCell			VARCHAR(5)
	, RPR_Revenue		INT
)

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT Period_No
			, CAL_Date
			, OHS_ID
			, Tech
			, CONVERT(VARCHAR(5), CONVERT(TIME, Res_StartTime)) AS Res_StartTime
			, WO_Status
			, WO_Status_CLR
			, Res_PrimeUnit
			, YearOf
			, MonthOf
			, WeekOf
			, DayOf
			, WO_Link
			, Service_Type
			, Cell_Valid
			, First_StartOfCellStr
			, WO_No
			, First_CellStr
			, Second_CellStr
			, StartCell
			, RPR_Revenue
	FROM
	(
		SELECT	D.AccountingPeriodNumber AS Period_No
				, CAL.CAL_Date
				, CAL.OHS_ID
				, CAL.Tech
				, RSE.Res_StartTime
				, RSE.Res_EndTime
				, RSE.WO_Status
				, RSE.WO_Status_CLR
				, RSE.Res_PrimeUnit
				, RSE.Res_InTransit
 
				-- report GROUP fields
				, D.AccountingPeriodYear			AS YearOf
				, D.AccountingPeriodMonth			AS MonthOf
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodWeek(CAL.CAL_Date)	AS WeekOf
				, DATEPART(WEEKDAY, CAL.CAL_Date)	AS DayOf
				, WO_Link
				, Service_Type
				-- IS A VALID SCHEDULE RECORD
				, CASE WHEN RSE.Customer_Name IS NULL THEN 0 ELSE 1 END AS Cell_Valid

				-- BASE date cell information string= WO, customer, cust#, City/ST, times
				-- version in SMALL
				, CASE WHEN RSE.WO_No IS NULL THEN NULL ELSE CASE WHEN  RSE.Res_Type = 1 THEN Res_PrimeUnit + ' WO:' ELSE 'WO:' END END AS First_StartOfCellStr
				, RSE.WO_No
			--	, '    Rev: ' 
			--		+ CASE	WHEN LEN(CONVERT(VARCHAR(10), CONVERT(INT, RSE.RPR_Revenue))) > 3 
			--				THEN '$' + LEFT(CONVERT(VARCHAR(10), CONVERT(INT, RSE.RPR_Revenue)), LEN(CONVERT(VARCHAR(10), CONVERT(INT, RSE.RPR_Revenue))) - 3) + ',' + RIGHT(CONVERT(VARCHAR(10), CONVERT(INT, RSE.RPR_Revenue)), 3) 
			--				ELSE '$' + CONVERT(VARCHAR(10), CONVERT(INT, RSE.RPR_Revenue)) END
				, CHAR(10)
					+ 'Status: ' + RSE.WO_Status 
					+ CHAR(10)
					+ LEFT(RSE.Customer_Name, 20) + '('+ RSE.Customer_No +')' 
					+ CHAR(10) 
					+ LEFT(RSE.Service_City, 25) + ',' + RSE.Service_State AS First_CellStr

				,  CASE WHEN RSE.Res_InTransit = 'SHIFT' THEN ''
						WHEN RSE.Res_InTransit = 'DRIVE' AND LEFT(RSE.Res_Breaks,2) = 'TO' THEN RSE.Res_Breaks ELSE 'TO ' + RSE.Res_Breaks END
					+ CASE WHEN RSE.Res_InTransit = 'SHIFT' THEN ' ' + CONVERT(VARCHAR(5), RSE.Res_ScreeningStart, 108) + '-' +  CONVERT(VARCHAR(5), RSE.Res_ScreeningStop, 108)
							ELSE ' ' + CONVERT(VARCHAR(5), RSE.Res_StartTime, 108) + '-' +  CONVERT(VARCHAR(5), RSE.Res_EndTime, 108) END
					+ CASE WHEN RSE.Res_Mileage = 0 THEN '' ELSE CHAR(10) + 'Miles: ' + CONVERT(varchar(5), RSE.Res_Mileage) END AS Second_CellStr
			
				-- Cell = half day, then start in AM or PM
				, CASE WHEN RSE.Res_StartTime IS NULL THEN ''
					WHEN DATEPART(hh, RSE.Res_StartTime) < 12 THEN 'AM' ELSE 'PM'
					END AS StartCell
				, CONVERT(INT, RSE.RPR_Revenue) AS RPR_Revenue
		FROM
		(
			SELECT	CAL_Date
					, No_ AS OHS_ID
					, Name AS Tech
			FROM
			(
				SELECT	@PARM_START AS CAL_Date
				UNION ALL
				SELECT	DATEADD(DAY, date_index, @PARM_START) AS CAL_Date
				FROM NAV_reports.dbo.NAV_dateindex
				WHERE date_index BETWEEN 1 AND DATEDIFF(DAY, @PARM_START, @PARM_STOP)
			) C
				CROSS JOIN dbo.[Examinetics$Resource] WHERE No_ IN (@PARM_OHS)
		) CAL 
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = CAL.CAL_Date
			LEFT OUTER JOIN
				(
					SELECT	RSE.Type					AS Res_Type
							, RSE.No_					AS OHS_ID
							, RSE.Date					AS Res_SchedDate
							, RSE.[Start Time]			AS Res_StartTime
							, RSE.screening_start		AS Res_ScreeningStart
							, RSE.[Stop Time]			AS Res_EndTime
							, RSE.screening_stop		AS Res_ScreeningStop
							, RSE.[Shift Code]			AS Res_ShiftID
							, WOH.No_					AS WO_No
							, C.set_code + '_' + WOH.No_ + '_' 
								+ RIGHT('0' + CONVERT(VARCHAR(2), MONTH(DATEADD(d, - DATEPART(dw, S.Service_Start_Date) + 1, S.Service_Start_Date))), 2)
								+ RIGHT('0' + CONVERT(VARCHAR(5), DAY(DATEADD(d, - DATEPART(dw, S.Service_Start_Date) + 1, S.Service_Start_Date))), 2)
								+ RIGHT(CONVERT(VARCHAR(5), YEAR(DATEADD(d, - DATEPART(dw, S.Service_Start_Date) + 1, S.Service_Start_Date))), 2) AS WO_Link

							, S.WO_Status				AS WO_Status
							, CASE WHEN S.WO_Status IN ('REQUESTED', 'VERBAL') THEN 'Red' ELSE 'Black' END AS WO_Status_CLR
							, CASE WHEN WOH.service_type = 'XRAY' THEN 'MMP' ELSE WOH.service_type END AS Service_Type
							, WOH.[Service Start Date]	AS ServiceStartDate
							, WOH.[Customer No_]		AS Customer_No
							, WOH.[Customer Name]		AS Customer_Name
							, WOH.[Service City]		AS Service_City
							, WOH.[Service State]		AS Service_State
							, WOH.[Primary Unit No_]	AS Res_PrimeUnit
							, RSE.[Purpose]				AS Res_InTransit
							, RSE.Mileage				AS Res_Mileage
							, RSE.[Break_Notes]			AS Res_Breaks
							, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_Revenue
					FROM  dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
						INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						LEFT OUTER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
																		AND RSE.Type = 1
					WHERE S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
				) AS RSE ON RSE.Res_SchedDate = CAL.CAL_Date
					AND RSE.OHS_ID = CAL.OHS_ID
	) T

--select * from #TBL_FINAL

SELECT	DISTINCT T.Period_No
		, T.CAL_Date
		, T.OHS_ID
		, T.Tech
		, T.WO_Status
		, T.WO_Status_CLR
		, T.Res_PrimeUnit
		, T.YearOf
		, T.MonthOf
		, T.WeekOf
		, T.DayOf
		, T.WO_Link
		, T1.WO_SharePoint
		, T.Service_Type
		, T.Cell_Valid
		, T.First_StartOfCellStr
		, T.WO_No
		, First_CellStr
		, STUFF((SELECT DISTINCT CHAR(10) + Second_CellStr
				FROM #TBL_FINAL 
				WHERE CAL_Date = T.CAL_Date
					AND WO_No = T.WO_No
					AND OHS_ID = T.OHS_ID
				--ORDER BY Res_StartTime
				FOR XML PATH('')),1,1,'') AS Second_CellStr
		, T.RPR_Revenue
FROM #TBL_FINAL T
	LEFT OUTER JOIN
		(
			SELECT	A.WO_No
					, 1 as WO_SharePoint
			FROM MIS_Reports.dbo.NAV_WO_Dispositions_V2 A
				INNER JOIN 
					(
						SELECT WO_No
								, MAX(ID) AS MAX_ID
						FROM MIS_Reports.dbo.NAV_WO_Dispositions_V2
						GROUP BY WO_No
					) B ON B.MAX_ID = A.ID
			WHERE A.SentRpt = 1 
				AND A.Deleted = 0 
				AND A.Error = 0
		) T1 ON T1.WO_No = T.WO_No
ORDER BY T.Tech
		, T.CAL_Date

