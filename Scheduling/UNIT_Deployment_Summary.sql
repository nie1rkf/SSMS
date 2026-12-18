DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = '8/29/2021'
SET @PARM_STOP	= '10/30/2021'

DECLARE @PARM_ProdDays	DEC(10,2)

IF OBJECT_ID('tempdb..#TBL_RES_NO') IS NOT NULL
    DROP TABLE #TBL_RES_NO

CREATE TABLE #TBL_RES_NO
(
	Unit_No				VARCHAR(25)
	, Unit_Resource_Group	VARCHAR(20)
	, Period			VARCHAR(25)
	, WE				DATETIME
	--, Region_Name		VARCHAR(30)
	--, CSC_Owner			VARCHAR(65)
	, Prod_Days	DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_RSE') IS NOT NULL
    DROP TABLE #TBL_RSE

CREATE TABLE #TBL_RSE
(
	Period		VARCHAR(25)
	, WE		DATETIME
	, CSC		VARCHAR(65)
	, Unit_No	VARCHAR(20)
	, Unit_Resource_Group	VARCHAR(20)
	, Unit_Days	DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Period		VARCHAR(25)
	, CSC_Owner	VARCHAR(250)
	, WE		DATETIME
	, Unit_No	VARCHAR(20)
	, Unit_Resource_Group	VARCHAR(20)
	, WE_Str	VARCHAR(5)
	, Unit_Days	DEC(10,2)
	, Prod_Days	DEC(10,2)
)

SET @PARM_ProdDays = (SELECT MIS_Reports.dbo.uf_NAV_DateDays(@PARM_START, @PARM_STOP, NULL))
--============================================================================================================
-- Create temp table with all the Fixed Assets (UNITS) with in the parameter date range
--============================================================================================================
INSERT INTO #TBL_RES_NO
	SELECT	T.Unit_No
			, T.Unit_Resource_Group
			, T.Period
			, T.WE
			--, COALESCE(A1.Region_Name, 'Not Assigned') AS Region_Name
			--, COALESCE(A1.CSC, 'Not Assigned') AS CSC_Owner
			, @PARM_ProdDays AS Prod_Days
	FROM
	(
		SELECT	FA.Unit_No
				, FA.Unit_Resource_Group
				, D.Period
				, C.WE
		FROM
		(

			SELECT	@PARM_START AS WE
			UNION ALL
			SELECT	DATEADD(DAY, date_index * 7, @PARM_START) AS WE
			FROM NAV_reports.dbo.NAV_dateindex
			WHERE date_index BETWEEN 1 AND DATEDIFF(WEEK, @PARM_START, @PARM_STOP)
		) C
			INNER JOIN 
				(
					SELECT DISTINCT AccountingPeriodNumber AS Period
							, WeekOf
					FROM MIS_Reports.dbo.Tableau_DimDate 
				) D ON D.WeekOf = C.WE
			CROSS JOIN
				(
					SELECT	DISTINCT No_ AS Unit_No
							, Class AS Unit_Resource_Group
					FROM dbo.[Examinetics$Resource Schedule Entry]
					WHERE Date BETWEEN @PARM_START AND @PARM_STOP
						AND Purpose = 'SHIFT'
						AND Type = 2
						AND No_ <> ''

					UNION ALL
					SELECT	'NUT' AS Unit_No
							, 'NUT' AS Unit_Resource_Group
				) FA
	) T
		LEFT OUTER JOIN
			(
				SELECT B.Unit_No
						, A.name AS Region_Name
						, A.[owner] AS CSC
						, A.date_start
						, A.date_stop
				FROM dbo.[Examinetics$region_mgmt] A
					INNER JOIN
						(
							SELECT	RR.target	AS Unit_No
									, MIN(RM.region_no) AS Region_No
									--, MAX(RM.productivity) AS MAX_Productivity
							FROM dbo.Examinetics$region_mgmt RM
								INNER JOIN dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
							WHERE RM.date_start <= @PARM_START
								AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > @PARM_STOP)
								AND RR.type = 'UNIT'
							GROUP BY RR.target
						) B ON B.Region_No = A.region_no
			) A1 ON A1.Unit_No = T.Unit_No

		--SELECT * FROM #TBL_RES_NO --WHERE Unit_No = 'UN10007'

INSERT INTO #TBL_RSE
	SELECT	D.Period
			, WE
			, CASE WHEN CHARINDEX('.', CSC) > 0 THEN LEFT(CSC, CHARINDEX('.', CSC) - 1) ELSE CSC END CSC_Owner
			, Unit_No
			, Unit_Resource_Group
			, SUM(Unit_Days) AS Unit_Days
	FROM
	(
		SELECT	DATEADD(DAY, - (DATEPART(WEEKDAY, S.Service_Date) -1), S.Service_Date) AS WE
				, WOH.[Account Administrator] AS CSC
				, CASE WHEN RSE.Unit_No IS NULL THEN
					CASE WHEN WOH.NUT_program = 1 THEN 'NUT' ELSE 'Unassign' END 
						ELSE RSE.Unit_No END Unit_No
				, CASE WHEN RSE.Unit_No IS NULL THEN
					CASE WHEN WOH.NUT_program = 1 THEN 'NUT' ELSE 'Unassign' END 
						ELSE RSE.Unit_Resource_Group END Unit_Resource_Group
				, WOH.NUT_program
				, WOL.Unit_Days	/ COALESCE(RSE.Unit_CT, 1) AS Unit_Days
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT	DISTINCT B.[Work Order No_] AS WO_No
							, B.No_ AS  Unit_No
							, U.Unit_Resource_Group
							, A.Unit_CT
					FROM dbo.[Examinetics$Resource Schedule Entry] B
						LEFT OUTER JOIN #TBL_RES_NO U ON U.Unit_No = B.No_ COLLATE Latin1_General_100_CI_AS
						INNER JOIN 
							(
								SELECT	[Work Order No_] AS WO_No
										, COUNT(DISTINCT No_) AS Unit_CT
								FROM dbo.[Examinetics$Resource Schedule Entry]
								WHERE Type = 2
									AND No_ <> ''
									AND Purpose = 'SHIFT'
								GROUP BY [Work Order No_]
							) A ON A.WO_No = B.[Work Order No_]
					WHERE B.Type = 2
						AND B.No_ <> ''
						AND B.Purpose = 'SHIFT'
				) RSE ON RSE.WO_No = WOH.No_
			-- WOL_OHS_Days & WOL_Unit_Days
			LEFT OUTER JOIN
				(
					SELECT	WO_No
							, CONVERT(DEC(10,1), SUM(Unit_Days)) AS Unit_Days
					FROM
					(
						SELECT	WO_No
								, CASE	WHEN WO_Status <> 'LOST' AND ((WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR WOL_Item LIKE 'COVID SCR%') AND CHARINDEX('NUT', WOL_Item) = 0)
										THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS Unit_Days
						FROM
						(
							SELECT	WOH.No_ AS WO_No
									, S.WO_Status
									, WOL.Type AS WOL_Type
									, WOL.No_ AS WOL_Item
									, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
													 CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
															ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																	CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																		ELSE WOL.[No_ Completed] END END END
													, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
															WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
															WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
															WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
															WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
									, CHARGE.OHS_day AS Charge_OHS_day
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
								INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
								INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
								LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
							WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
								AND  WOL.Type = 'CHARGE'
						) T
					) B	
					GROUP BY B.WO_No
				) WOL ON WOL.WO_No = WOH.No_

		WHERE S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
			AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
	) B
		INNER JOIN 
			(
				SELECT DISTINCT AccountingPeriodNumber AS Period
						, WeekOf
				FROM MIS_Reports.dbo.Tableau_DimDate 
			) D ON D.WeekOf = B.WE
	GROUP BY D.Period
			, WE
			, CSC
			, Unit_No
			, Unit_Resource_Group

	--SELECT * FROM #TBL_RSE -- WHERE Unit_No = 'UN10006'

INSERT INTO #TBL_FINAL
	SELECT Period		
		   , CSC_Owner
		   , WE		
		   , Unit_No
		   , Unit_Resource_Group
		   , WE_Str	
		   , SUM(Unit_Days) AS Unit_Days
		   , Prod_Days
	FROM
	(
		SELECT	COALESCE(T.Period, FA.Period) AS Period
				, COALESCE(T.WE, FA.WE) AS WE
				, COALESCE(T.Unit_No, FA.Unit_No) AS Unit_No
				, COALESCE(T.Unit_Resource_Group, FA.Unit_Resource_Group) AS Unit_Resource_Group
				, LEFT(CONVERT(VARCHAR(20), COALESCE(T.WE, FA.WE), 1), 5 ) AS WE_Str
				, STUFF((	SELECT DISTINCT ';' + CSC
							FROM #TBL_RSE 
							WHERE Unit_No = FA.Unit_No 
								--AND Period = COALESCE(T.Period, FA.Period)
							FOR XML PATH('')),1,1,''
						) AS CSC_Owner
				, COALESCE(SUM(T.Unit_Days), 0) AS Unit_Days
				, FA.Prod_Days
		FROM #TBL_RES_NO FA
			LEFT OUTER JOIN #TBL_RSE T ON T.Unit_No = FA.Unit_No-- COLLATE SQL_Latin1_General_CP1_CI_AS
									AND T.WE = FA.WE
		GROUP BY COALESCE(T.Period, FA.Period)
				, COALESCE(T.Unit_No, FA.Unit_No)
				, COALESCE(T.Unit_Resource_Group, FA.Unit_Resource_Group)
				, COALESCE(T.WE, FA.WE)
				, T.CSC
				, FA.Prod_Days
				, FA.Unit_No 
		--HAVING COALESCE(SUM(T.PROD_Days),0) > 0
	) X
	GROUP BY Period		
		   , CSC_Owner
		   , WE		
		   , Unit_No
		   , Unit_Resource_Group
		   , WE_Str	
		   , Prod_Days

	--select * from #TBL_FINAL where Unit_No = 'UN10006'


SELECT	*
		, CASE	WHEN Unit_Days = 0 THEN 'Red'
				WHEN Unit_Days > 0 AND Unit_Days <= 2.5 THEN 'Yellow'
				WHEN Unit_Days BETWEEN 3 AND 3.5 THEN 'Orange'
				END AS BACKGROUND_COLOR
FROM #TBL_FINAL
WHERE Unit_No <> 'NUT'
--and Unit_No = 'UN10006'
ORDER BY CSC_Owner
		, Unit_No
		, WE
