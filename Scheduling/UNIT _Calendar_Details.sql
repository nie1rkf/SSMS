DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE @PARM_SERVICE	VARCHAR(20)
DECLARE @PARM_UNIT		VARCHAR(20)

SET @PARM_PERIOD	= 'PERIOD 3 2019'
SET @PARM_SERVICE	= 'MMP'
SET @PARM_UNIT		= 'UN10007'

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
	, UNIT_No			VARCHAR(25)
	, Res_StartTime		DATETIME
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
	, OHS_Resources		VARCHAR(800)
	, MMP_TECH			INT
	, XRAY_TECH			INT
	, PHLEBOTOMIST		INT
	, PHYSICIAN			INT
)


INSERT INTO #TBL_FINAL
	SELECT	DISTINCT Period_No
			, CAL_Date
			, UNIT_No
			, Res_StartTime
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
			--, 'Tech(s): ' + CONVERT(VARCHAR(1), MMP_TECH) 
			, CASE WHEN COALESCE(XRAY_TECH, 0) > 0 THEN 'XRAY Tech: Yes' ELSE '' END
				+ CASE WHEN COALESCE(XRAY_TECH, 0) > 0 AND COALESCE(PHLEBOTOMIST, 0) > 0 THEN + CHAR(10) + 'Phlebotomist: Yes' 
					WHEN COALESCE(XRAY_TECH, 0) = 0 AND COALESCE(PHLEBOTOMIST, 0) > 0 THEN + 'Phlebotomist: Yes'  ELSE '' END
				+ CASE WHEN (COALESCE(XRAY_TECH, 0) > 0 OR COALESCE(PHLEBOTOMIST, 0) > 0) AND COALESCE(PHYSICIAN, 0) > 0 THEN + CHAR(10) + 'Physician: Yes' 
					WHEN COALESCE(XRAY_TECH, 0) = 0 AND COALESCE(PHLEBOTOMIST, 0) = 0 AND COALESCE(PHYSICIAN, 0) > 0 THEN + 'Physician: Yes' ELSE '' END AS OHS_Resources
			, MMP_TECH
			, XRAY_TECH
			, PHLEBOTOMIST
			, PHYSICIAN
	FROM
	(
		SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(CAL.CAL_Date) AS Period_No
				, CAL.CAL_Date
				, CAL.UNIT_No
				, RSE.Res_StartTime
				, RSE.Res_EndTime
				, RSE.WO_Status
				, RSE.WO_Status_CLR
				, RSE.Res_PrimeUnit
				, RSE.Res_InTransit
 
				-- report GROUP fields
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(CAL.CAL_Date)	AS YearOf
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodMonth(CAL.CAL_Date) AS MonthOf
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodWeek(CAL.CAL_Date) AS WeekOf
				, DATEPART(dw, CAL.CAL_Date)	AS DayOf
				, WO_Link
				, Service_Type
				-- IS A VALID SCHEDULE RECORD
				, CASE WHEN RSE.Customer_Name IS NULL THEN 0 ELSE 1 END AS Cell_Valid

				-- BASE date cell information string= WO, customer, cust#, City/ST, times
				-- version in SMALL
				, CASE WHEN RSE.WO_No IS NULL THEN NULL ELSE CASE WHEN  RSE.Res_Type = 1 THEN Res_PrimeUnit + ' WO:' ELSE 'WO:' END END AS First_StartOfCellStr
				, RSE.WO_No
				--, '    Rev: ' 
				--	+ CASE	WHEN LEN(CONVERT(VARCHAR(10), CONVERT(INT, RSE.RPR_Revenue))) > 3 
				--			THEN '$' + LEFT(CONVERT(VARCHAR(10), CONVERT(INT, RSE.RPR_Revenue)), LEN(CONVERT(VARCHAR(10), CONVERT(INT, RSE.RPR_Revenue))) - 3) + ',' + RIGHT(CONVERT(VARCHAR(10), CONVERT(INT, RSE.RPR_Revenue)), 3) 
				--			ELSE '$' + CONVERT(VARCHAR(10), CONVERT(INT, RSE.RPR_Revenue)) END
				, CHAR(10)
					+ 'Status: ' + RSE.WO_Status 
					+ CHAR(10)
					+ LEFT(RSE.Customer_Name, 20) + '('+ RSE.Customer_No +')' 
					+ CHAR(10) 
					+ LEFT(RSE.Service_City, 25) + ',' + RSE.Service_State AS First_CellStr

				, RSE.Res_InTransit + ' '
					+ CASE WHEN RSE.Res_InTransit = 'SHIFT' THEN ''
						WHEN RSE.Res_InTransit = 'DRIVE' AND LEFT(RSE.Res_Breaks,2) = 'TO' THEN RSE.Res_Breaks ELSE 'TO ' + RSE.Res_Breaks END
					+ CASE WHEN RSE.Res_InTransit = 'SHIFT' THEN ' ' + CONVERT(VARCHAR(5), RSE.Res_ScreeningStart, 108) + '-' +  CONVERT(VARCHAR(5), RSE.Res_ScreeningStop, 108)
							ELSE ' ' + CONVERT(VARCHAR(5), RSE.Res_StartTime, 108) + '-' +  CONVERT(VARCHAR(5), RSE.Res_EndTime, 108) END
					+ CASE WHEN RSE.Res_Mileage = 0 THEN '' ELSE CHAR(10) + 'Miles: ' + CONVERT(varchar(5), RSE.Res_Mileage) END AS Second_CellStr
			
				-- Cell = half day, then start in AM or PM
				, CASE WHEN RSE.Res_StartTime IS NULL THEN ''
					WHEN DATEPART(hh, RSE.Res_StartTime) < 12 THEN 'AM' ELSE 'PM'
					END AS StartCell
				, CONVERT(INT, RSE.RPR_Revenue) AS RPR_Revenue
				, RSE.MMP_TECH
				, RSE.XRAY_TECH
				, RSE.PHLEBOTOMIST
				, RSE.PHYSICIAN
		FROM
		(
			SELECT	CAL_Date
					, No_ AS UNIT_No
			FROM
			(
				SELECT	@PARM_START AS CAL_Date
				UNION ALL
				SELECT	DATEADD(DAY, date_index, @PARM_START) AS CAL_Date
				FROM NAV_reports.dbo.NAV_dateindex
				WHERE date_index BETWEEN 1 AND DATEDIFF(DAY, @PARM_START, @PARM_STOP)
			) C
				CROSS JOIN dbo.[Examinetics$Fixed Asset] WHERE No_ IN (@PARM_UNIT) -- ('UN10001', 'UN10002') --
		) CAL 
			LEFT OUTER JOIN
				(
					SELECT	RSE.Type					AS Res_Type
							, RSE.No_					AS UNIT_No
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
							, COALESCE(MMP.MMP_TECH, 0)			AS MMP_TECH
							, CASE WHEN COALESCE(WOLX.XRAY_TECH, 0) > 0 THEN 1 ELSE 0 END AS XRAY_TECH
							, COALESCE(WOLB.PHLEBOTOMIST, 0)	AS PHLEBOTOMIST
							, COALESCE(WOLP.PHYSICIAN, 0)		AS PHYSICIAN
					FROM  dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
						INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						LEFT OUTER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
						LEFT OUTER JOIN
							(
								SELECT	[Work Order No_] AS WO_No
										, COUNT(DISTINCT No_) AS MMP_TECH
								FROM dbo.[Examinetics$Resource Schedule Entry]
								WHERE Type = 2
									AND No_ <> ''
								GROUP BY [Work Order No_]
							) MMP ON MMP.WO_No = WOH.No_
						LEFT OUTER JOIN
							(
								SELECT	WO_No
										, SUM(XRAY_TECH) AS XRAY_TECH
								FROM
								(								
									SELECT	DISTINCT A.[Work Order No_] AS WO_No
											, 1 AS XRAY_TECH
									FROM  dbo.[Examinetics$Work Order Line] A
										INNER JOIN dbo.[Examinetics$test] B ON B.test_no = A.No_
																		AND B.dp_table IN ('XRAY', 'ILOX')
									UNION ALL
									SELECT	DISTINCT A.[Work Order No_] AS WO_No
											, 1 AS XRAY_TECH
									FROM  dbo.[Examinetics$Work Order Line] A
										INNER JOIN dbo.Examinetics$panel P ON P.panel_no = A.No_
										INNER JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
										INNER JOIN dbo.[Examinetics$test] B ON B.test_no = PL.test_no
																		AND B.dp_table IN ('XRAY', 'ILOX')
								) X
								GROUP BY WO_No
							) WOLX ON WOLX.WO_No = WOH.No_
						LEFT OUTER JOIN
							(
								SELECT	DISTINCT A.[Work Order No_] AS WO_No
										, 1 AS PHLEBOTOMIST
								FROM  dbo.[Examinetics$Work Order Line] A
									INNER JOIN dbo.[Examinetics$test] B ON B.test_no = A.No_
																	AND B.dp_table IN ('BLOODRESULT')
							) WOLB ON WOLB.WO_No = WOH.No_
						LEFT OUTER JOIN
							(
								SELECT	WO_No
										, SUM(PHYSICIAN) AS PHYSICIAN
								FROM
								(								
									SELECT	DISTINCT [Work Order No_] AS WO_No
											, 1 AS PHYSICIAN
									FROM  dbo.[Examinetics$Work Order Line]
									WHERE No_ = 'PHYSICIAN FEE'

									UNION ALL
									SELECT	DISTINCT A.[Work Order No_] AS WO_No
											, 1 AS PHYSICIAN
									FROM  dbo.[Examinetics$Work Order Line] A
										INNER JOIN dbo.Examinetics$panel P ON P.panel_no = A.No_
										INNER JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
										INNER JOIN dbo.[Examinetics$test] B ON B.test_no = PL.test_no
																		AND B.test_no IN ('1640', '1040')
								) X
								GROUP BY WO_No
							) WOLP ON WOLP.WO_No = WOH.No_
					WHERE S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
				) AS RSE ON RSE.Res_SchedDate = CAL.CAL_Date
					AND RSE.UNIT_No = CAL.UNIT_No
	) T


--select * from #TBL_FINAL where WO_No = '457983'

SELECT	T.Period_No
		, T.CAL_Date
		, T.UNIT_No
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
		, STUFF(
			(	SELECT CHAR(10) + Second_CellStr
				FROM #TBL_FINAL 
				WHERE CAL_Date = T.CAL_Date
					and WO_No = T.WO_No
				ORDER BY Res_StartTime
				FOR XML PATH('')),1,1,''
			) AS Second_CellStr
		, T.OHS_Resources
		, T.RPR_Revenue
		, T.MMP_TECH
		, T.XRAY_TECH
		, T.PHLEBOTOMIST
		, T.PHYSICIAN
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
ORDER BY T.UNIT_No
		, T.CAL_Date
