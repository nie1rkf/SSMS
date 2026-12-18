DECLARE @PARM_RES	VARCHAR(25)
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_Plan		VARCHAR(20)

--SET @PARM_RES = '100709'
--SET @PARM_RES = '100798'
SET @PARM_RES = 'ALL'
SET @PARM_START = '8/17/2014'
SET @PARM_STOP = '8/23/2014'
SET @PARM_Plan = '2014_PLAN'

DECLARE @TBL_TEMP TABLE
(
	OHS_ID				VARCHAR(20)
	, OHS_NAME			VARCHAR(30)
	, DATE				DATETIME
	, DOW				INT
	, Breakfast			DEC(7,2)
	, Lunch				DEC(7,2)
	, Dinner			DEC(7,2)
	, Lodging			DEC(7,2)
	, Breakfast_Not_Pd	INT
	, Lunch_Not_Pd		INT
	, Dinner_Not_Pd		INT
	, Lodging_Not_Pd	INT
	, [Reason Code]		VARCHAR(50)
)

DECLARE @TBL_WOs_TEMP TABLE
(
	OHS_ID				VARCHAR(20)
	, OHS_NAME			VARCHAR(30)
	, WE				DATETIME
	, DATE				DATETIME
	, DATETIME			DATETIME
	, DOW				INT
	, Breakfast			INT
	, Lunch				INT
	, Dinner			INT
	, ST				VARCHAR(10)
	, Lodging			INT
	, WO_No				VARCHAR(20)
	, Breakfast_Not_Pd	INT
	, Lunch_Not_Pd		INT
	, Dinner_Not_Pd		INT
	, Lodging_Not_Pd	INT
	, [Reason Code]		VARCHAR(50)
)

DECLARE @TBL_WOs TABLE
(
	OHS_ID				VARCHAR(20)
	, OHS_NAME			VARCHAR(30)
	, WE				DATETIME
	, DATE				DATETIME
	, DOW				INT
	, Breakfast			INT
	, Lunch				INT
	, Dinner			INT
	, ST				VARCHAR(500)
	, Lodging			INT
	, WO_LIST			VARCHAR(500)
	, Breakfast_Not_Pd	INT
	, Lunch_Not_Pd		INT
	, Dinner_Not_Pd		INT
	, Lodging_Not_Pd	INT
	, [Reason Code]		VARCHAR(500)
)

DECLARE @TBL_FINAL TABLE
(
	OHS_ID			VARCHAR(20)
	, OHS_NAME		VARCHAR(30)
	, WE			DATETIME
	, PER_CATEGORY	VARCHAR(20)
	, PER_SORT		INT
	, SUN			DEC(7,2)
	, MON			DEC(7,2)
	, TUE			DEC(7,2)
	, WED			DEC(7,2)
	, THR			DEC(7,2)
	, FRI			DEC(7,2)
	, SAT			DEC(7,2)
	, TOT			DEC(7,2)
	, SUN_NOT_PD	INT
	, MON_NOT_PD	INT
	, TUE_NOT_PD	INT
	, WED_NOT_PD	INT
	, THR_NOT_PD	INT
	, FRI_NOT_PD	INT
	, SAT_NOT_PD	INT
)

INSERT INTO @TBL_TEMP
	SELECT	DISTINCT P.employee_no AS OHS_ID
			, R.NAME AS OHS_NAME
			, P.Date
			, DATEPART(dw, P.Date) AS DOW
			, CASE WHEN P.breakfast_not_paid = 1 THEN 0 ELSE P.breakfast_actual	* B.budg_audio_breakfast	END AS Breakfast
			, CASE WHEN P.lunch_not_paid	 = 1 THEN 0 ELSE P.lunch_actual		* B.budg_audio_lunch		END	AS Lunch
			, CASE WHEN P.dinner_not_paid	 = 1 THEN 0 ELSE P.dinner_actual	* B.budg_audio_dinner		END AS Dinner
			, CASE WHEN P.lodging_not_paid	 = 1 THEN 0 ELSE P.lodging_actual	* B.budg_lodging_default 	END AS Lodging
			, P.breakfast_not_paid								AS Breakfast_Not_Pd	
			, P.lunch_not_paid									AS Lunch_Not_Pd		
			, P.dinner_not_paid									AS Dinner_Not_Pd		
			, P.lodging_not_paid								AS Lodging_Not_Pd
			, OS.description									AS Reason_Code
	FROM dbo.[Examinetics$Per Diem] P
		INNER JOIN dbo.[Examinetics$EXM_Budget_NEW] B ON MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(B.month_date) = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(P.Date)
													AND B.[entry_type] = 'PLAN'
													AND B.[plan_type] = @PARM_Plan
		INNER JOIN dbo.[Examinetics$Resource] R ON R.No_ = P.employee_no
		LEFT OUTER JOIN dbo.[Examinetics$Option_Settings] OS ON OS.type = 'PERDIEMREASON'
														AND OS.setting = P.reason_code
	WHERE (P.employee_no = @PARM_RES OR @PARM_RES = 'ALL')
		AND P.Date BETWEEN @PARM_START AND @PARM_STOP

 --SELECT * FROM @TBL_TEMP ORDER BY OHS_NAME

 INSERT INTO @TBL_WOs_TEMP
	--  Insert OHS's with PerDiems
	SELECT	DISTINCT T.OHS_ID
			, T.OHS_NAME
			, DATEADD(d, - DATEPART(dw, T.DATE) + 1, T.DATE) AS WE
			, T.DATE
			, CASE	WHEN T.Lodging <> 0 OR (T.Lodging = 0 AND Lodging_Not_Pd = 1)
					THEN T.DATE + COALESCE(CONVERT(DATETIME, CONVERT(VARCHAR(8), MAX_STOP_TIME, 108)), 0) 
					ELSE T.DATE END AS DATETIME
			, T.DOW
			, T.Breakfast
			, T.Lunch
			, T.Dinner
			, CASE	WHEN T.Lodging <> 0 AND (WOH.[Service State] = '' OR RSE.WO_No IS NULL) THEN NULL
					WHEN T.Lodging <> 0 OR (T.Lodging = 0 AND Lodging_Not_Pd = 1) THEN WOH.[Service State] END AS ST

			, CASE	WHEN T.Lodging <> 0 AND (WOH.[Service State] = '' OR RSE.WO_No IS NULL) THEN T.Lodging
					WHEN T.Lodging <> 0 AND (WOH.[Service State] <> '' OR RSE.WO_No IS NOT NULL) THEN S.[Per_Diem] END AS Lodging
			, COALESCE(RSE.WO_No, 'N/A') AS WO_No
			, T.Breakfast_Not_Pd
			, T.Lunch_Not_Pd		
			, T.Dinner_Not_Pd		
			, T.Lodging_Not_Pd	
			, T.[Reason Code]
	FROM @TBL_TEMP T
		LEFT OUTER JOIN 
			(
				SELECT	No_ AS RSE_No
						, [Work Order No_] AS WO_No
						, Date
						, CONVERT(DATETIME, CONVERT(VARCHAR(10), MAX(Date), 120)) + CONVERT(DATETIME, CONVERT(VARCHAR(8), MAX([Stop Time]), 108)) AS MAX_STOP_TIME
				FROM dbo.[Examinetics$Resource Schedule Entry]
				WHERE Date BETWEEN @PARM_START AND @PARM_STOP
				GROUP BY No_
						, [Work Order No_]
						, Date
			) RSE ON RSE.RSE_No = T.OHS_ID
				AND T.DATE = RSE.Date
		LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.WO_No
		LEFT OUTER JOIN dbo.[Examinetics$State_PerDiem] S ON S.[State] = WOH.[Service State]

	--  Insert OHS's WITHOUGH PerDiems
	UNION ALL
	SELECT	RSE.No_ AS OHS_ID
			, R.NAME AS OHS_NAME
			, DATEADD(d, - DATEPART(dw, RSE.DATE) + 1, RSE.DATE) AS WE
			, RSE.DATE
			, RSE.DATE + COALESCE(CONVERT(DATETIME, CONVERT(VARCHAR(8), MAX(RSE.[Stop Time]), 108)), 0) AS DATETIME
			, DATEPART(dw, RSE.Date) AS DOW
			, 0 AS Breakfast
			, 0 AS Lunch
			, 0 AS Dinner
			, NULL AS ST
			, 0 AS Lodging
			, 'N/A' AS WO_No
			, NULL AS Breakfast_Not_Pd
			, NULL AS Lunch_Not_Pd		
			, NULL AS Dinner_Not_Pd		
			, NULL AS Lodging_Not_Pd	
			, NULL AS Reason_Code
	FROM [dbo].[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
		INNER JOIN dbo.[Examinetics$Resource] R ON R.No_ = RSE.No_
		LEFT OUTER JOIN dbo.[Examinetics$State_PerDiem] S ON S.[State] = WOH.[Service State]
		LEFT OUTER JOIN @TBL_TEMP T ON T.OHS_ID = RSE.No_
									AND T.DATE = RSE.Date
	WHERE (RSE.No_ = @PARM_RES OR @PARM_RES = 'ALL')
		AND RSE.DATE BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.STATUS NOT IN ('CLOSED', 'CANCELLED')
		AND T.DATE IS NULL
	GROUP BY RSE.No_
			, R.NAME
			, RSE.DATE
			, WOH.[Service State]
			, S.[Per_Diem]
			, WOH.No_
			, T.Lodging

SELECT * FROM @TBL_WOs_TEMP T ORDER BY OHS_NAME, DATE

INSERT INTO @TBL_WOs
	SELECT	DISTINCT T.OHS_ID	
					, T.OHS_NAME
					, T.WE	
					, T.DATE
					--, T1.DATETIME
					, T.DOW
					, T.Breakfast	
					, T.Lunch		
					, T.Dinner	
					, STUFF(
							(	SELECT ',' + ST
								FROM @TBL_WOs_TEMP 
								WHERE OHS_ID = T.OHS_ID 
									AND DATE = T.DATE
								ORDER BY DATETIME
								FOR XML PATH('')),1,1,''
							) AS ST
					, T.Lodging
					, STUFF(
							(	SELECT CHAR(10) + WO_No
								FROM @TBL_WOs_TEMP 
								WHERE OHS_ID = T.OHS_ID 
									AND DATE = T.DATE
								FOR XML PATH('')),1,1,''
							) AS WO_LIST
					, T.Breakfast_Not_Pd
					, T.Lunch_Not_Pd		
					, T.Dinner_Not_Pd		
					, T.Lodging_Not_Pd	
					, T.[Reason Code]
			FROM @TBL_WOs_TEMP T
				INNER JOIN
					(
						SELECT	OHS_ID
								, DATE
								, MAX(DATETIME) AS DATETIME
						FROM @TBL_WOs_TEMP
						GROUP BY OHS_ID
								, DATE
					) T1 ON T1.OHS_ID = T.OHS_ID
						AND T1.DATETIME = T.DATETIME

--SELECT * FROM @TBL_WOs ORDER BY OHS_NAME

-- Insert Daily numbers for the @TBL_FINAL table
INSERT INTO @TBL_FINAL
	SELECT	OHS_ID
			, OHS_NAME
			, WE
			, PER_CATEGORY
			, PER_SORT
			, COALESCE([1], 0) AS SUN
			, COALESCE([2], 0) AS MON
			, COALESCE([3], 0) AS TUE
			, COALESCE([4], 0) AS WED
			, COALESCE([5], 0) AS THR
			, COALESCE([6], 0) AS FRI
			, COALESCE([7], 0) AS SAT
			, COALESCE([1], 0) + COALESCE([2], 0) + COALESCE([3], 0) + COALESCE([4], 0) + COALESCE([5], 0) + COALESCE([6], 0) + COALESCE([7], 0) AS TOT
			, 0 AS SUN_NOT_PD
			, 0 AS MON_NOT_PD
			, 0 AS TUE_NOT_PD
			, 0 AS WED_NOT_PD
			, 0 AS THR_NOT_PD
			, 0 AS FRI_NOT_PD
			, 0 AS SAT_NOT_PD
	FROM 
	(
		SELECT	OHS_ID
				, OHS_NAME
				, DATEADD(d, - DATEPART(dw, DATE) + 1, DATE) AS WE
				, DOW
				, PER_CATEGORY
				, CASE	WHEN PER_CATEGORY = 'Breakfast' THEN 1
						WHEN PER_CATEGORY = 'Lunch' THEN 2
						WHEN PER_CATEGORY = 'Dinner' THEN 3
						WHEN PER_CATEGORY = 'Lodging' THEN 4
						END AS PER_SORT
				, PERDIEM
		FROM @TBL_WOs S
		UNPIVOT
			(
				PERDIEM FOR PER_CATEGORY IN (Breakfast, Lunch, Dinner, Lodging)
			) UNPIV
	) R
	PIVOT
		(
			SUM(PERDIEM) FOR DOW IN ([1], [2], [3], [4], [5], [6], [7])
		) PIV

--  Insert Weekly Totals
INSERT INTO @TBL_FINAL
	SELECT	OHS_ID
			, OHS_NAME
			, WE
			, 'Total' PER_CATEGORY
			, 9 AS PER_SORT
			, SUM(SUN) AS SUN
			, SUM(MON) AS MON
			, SUM(TUE) AS TUE
			, SUM(WED) AS WED
			, SUM(THR) AS THR
			, SUM(FRI) AS FRI
			, SUM(SAT) AS SAT
			, SUM(TOT) AS TOT
			, 0 AS SUN_NOT_PD
			, 0 AS MON_NOT_PD
			, 0 AS TUE_NOT_PD
			, 0 AS WED_NOT_PD
			, 0 AS THR_NOT_PD
			, 0 AS FRI_NOT_PD
			, 0 AS SAT_NOT_PD
	FROM @TBL_FINAL
	GROUP BY OHS_ID
			, OHS_NAME
			, WE

-- Update the Not Paid Columns
UPDATE T
SET   T.SUN_NOT_PD = A.SUN_NOT_PD
	, T.MON_NOT_PD = A.MON_NOT_PD
	, T.TUE_NOT_PD = A.TUE_NOT_PD
	, T.WED_NOT_PD = A.WED_NOT_PD
	, T.THR_NOT_PD = A.THR_NOT_PD
	, T.FRI_NOT_PD = A.FRI_NOT_PD
	, T.SAT_NOT_PD = A.SAT_NOT_PD
FROM @TBL_FINAL T
	INNER JOIN
		(
			SELECT	OHS_ID
				, WE
				, PER_SORT
				, COALESCE([1], 0) AS SUN_NOT_PD
				, COALESCE([2], 0) AS MON_NOT_PD
				, COALESCE([3], 0) AS TUE_NOT_PD
				, COALESCE([4], 0) AS WED_NOT_PD
				, COALESCE([5], 0) AS THR_NOT_PD
				, COALESCE([6], 0) AS FRI_NOT_PD
				, COALESCE([7], 0) AS SAT_NOT_PD
			FROM 
			(
				SELECT	OHS_ID
						, DATEADD(d, - DATEPART(dw, DATE) + 1, DATE) AS WE
						, DOW
						, CASE	WHEN PER_CATEGORY = 'Breakfast_Not_Pd' THEN 1
								WHEN PER_CATEGORY = 'Lunch_Not_Pd' THEN 2
								WHEN PER_CATEGORY = 'Dinner_Not_Pd' THEN 3
								WHEN PER_CATEGORY = 'Lodging_Not_Pd' THEN 4
								END AS PER_SORT
						, PER_NOT_PD
				FROM @TBL_WOs S
				UNPIVOT
					(
						PER_NOT_PD FOR PER_CATEGORY IN (Breakfast_Not_Pd, Lunch_Not_Pd, Dinner_Not_Pd, Lodging_Not_Pd)
					) UNPIV
			) R
			PIVOT
				(
					SUM(PER_NOT_PD) FOR DOW IN ([1], [2], [3], [4], [5], [6], [7])
				) PIV
		) A ON A.OHS_ID		= T.OHS_ID
			AND A.WE		= T.WE
			AND A.PER_SORT	= T.PER_SORT

-- select * from @TBL_FINAL ORDER BY OHS_NAME, WE, PER_SORT


SELECT	OHS_ID
		, OHS_NAME
		, WE
		, PER_CATEGORY
		, PER_SORT
		, CONVERT(VARCHAR(500), '$' + CONVERT(VARCHAR(10), SUN)) 
			+ CASE WHEN SUN_NOT_PD = 1 THEN ' *' ELSE '' END AS SUN
		, CONVERT(VARCHAR(500), '$' + CONVERT(VARCHAR(10), MON)) 
			+ CASE WHEN MON_NOT_PD = 1 THEN ' *' ELSE '' END AS MON
		, CONVERT(VARCHAR(500), '$' + CONVERT(VARCHAR(10), TUE)) 
			+ CASE WHEN TUE_NOT_PD = 1 THEN ' *' ELSE '' END AS TUE
		, CONVERT(VARCHAR(500), '$' + CONVERT(VARCHAR(10), WED))
			+ CASE WHEN WED_NOT_PD = 1 THEN ' *' ELSE '' END AS WED
		, CONVERT(VARCHAR(500), '$' + CONVERT(VARCHAR(10), THR))
			+ CASE WHEN THR_NOT_PD = 1 THEN ' *' ELSE '' END AS THR
		, CONVERT(VARCHAR(500), '$' + CONVERT(VARCHAR(10), FRI))
			+ CASE WHEN FRI_NOT_PD = 1 THEN ' *' ELSE '' END AS FRI
		, CONVERT(VARCHAR(500), '$' + CONVERT(VARCHAR(10), SAT))
			+ CASE WHEN SAT_NOT_PD = 1 THEN ' *' ELSE '' END AS SAT
		, CONVERT(VARCHAR(500), '$' + CONVERT(VARCHAR(10), SUN + MON + TUE + WED + THR + FRI + SAT)) AS TOT
FROM @TBL_FINAL

UNION ALL
SELECT	OHS_ID
		, OHS_NAME
		, WE
		, PER_CATEGORY
		, PER_SORT
		, CASE	WHEN PER_SORT = 0		THEN COALESCE([1], 'N/A') 
				WHEN PER_SORT IN (7, 8) THEN COALESCE([1], 0) END AS SUN
		, CASE	WHEN PER_SORT = 0		THEN COALESCE([2], 'N/A') 
				WHEN PER_SORT IN (7, 8)	THEN COALESCE([2], 0) END AS MON
		, CASE	WHEN PER_SORT = 0		THEN COALESCE([3], 'N/A') 
				WHEN PER_SORT IN (7, 8)	THEN COALESCE([3], 0) END AS TUE		
		, CASE	WHEN PER_SORT = 0		THEN COALESCE([4], 'N/A') 
				WHEN PER_SORT IN (7, 8)	THEN COALESCE([4], 0) END AS WED		
		, CASE	WHEN PER_SORT = 0		THEN COALESCE([5], 'N/A') 
				WHEN PER_SORT IN (7, 8)	THEN COALESCE([5], 0) END AS THR		
		, CASE	WHEN PER_SORT = 0		THEN COALESCE([6], 'N/A') 
				WHEN PER_SORT IN (7, 8)	THEN COALESCE([6], 0) END AS FRI		
		, CASE	WHEN PER_SORT = 0		THEN COALESCE([7], 'N/A') 
				WHEN PER_SORT IN (7, 8)	THEN COALESCE([7], 0) END AS SAT		
		, NULL AS TOT
FROM
(	
	SELECT	OHS_ID
			, OHS_NAME
			, WE
			, DOW
			, PER_CATEGORY
			, CASE WHEN PER_CATEGORY = 'WO_LIST' THEN 0
				WHEN PER_CATEGORY = 'State' THEN 7
				WHEN PER_CATEGORY = 'Reason Code' THEN 8
				END AS PER_SORT
			, TEST
	FROM
	(
		SELECT	OHS_ID
				, OHS_NAME
				, WE
				, DOW
				, ST AS State
				, WO_LIST
				, [Reason Code]
		FROM @TBL_WOs
	) S
	UNPIVOT
		(
			TEST FOR PER_CATEGORY IN (State, WO_LIST, [Reason Code])
		) UNPIV
	) R
	PIVOT
		(
			MAX(TEST) FOR DOW IN ([1], [2], [3], [4], [5], [6], [7])
		) PIV
WHERE PER_SORT <> 8
ORDER BY OHS_NAME
		, WE
		, PER_SORT
		