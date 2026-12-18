DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '1/17/2016'	
SET	@PARM_STOP	= '1/23/2016'

SELECT	WOH.No_						AS WO_No
		, DATENAME(weekday, RF.TEST_DTE) AS DOW
		, WOH.[Service Start Date]	AS Service_Start_Date
		, RF.TEST_DTE				AS TEST_DTE
		, S.WO_Status				AS WO_Status
		, C.[Company No_]			AS Company_No
		, C.[Company Name]			AS Company_Name
		, C.No_						AS Customer_No
		, C.Name					AS Customer_Name
		, COALESCE(NULLIF(C.City, 0) + ', ', 0) + C.County	AS CityState
		, CASE WHEN RF.UNIT IS NULL AND WOH.NUT_program = 1 THEN 'NUT' ELSE RF.UNIT END AS UNIT
		, RF.OHS_NAME				AS OHS_NAME
		, RF.ScreeningTimes			AS ScreeningTimes
FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXAM_PROD.dbo.[Examinetics$Customer] C ON c.No_ = WOH.[Customer No_]
	INNER JOIN
		(
			SELECT DISTINCT WO_No
			FROM
			(
				SELECT	W.[Work Order No_] AS WO_No
				FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXAM_PROD.dbo.Examinetics$panel P ON P.panel_no = W.No_
					INNER JOIN EXAM_PROD.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
					INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = PL.test_no
				WHERE W.[Billing Option] <> 'CANCELLED'
					AND TYPE = 'PANEL'
					AND (T.dp_table = 'RESPFIT'
						OR T.dp_table = 'EXM_Clearance')
				UNION ALL
				SELECT	W.[Work Order No_] AS WO_No
				FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = W.No_
				WHERE W.[Billing Option] <> 'CANCELLED'
					AND TYPE = 'TEST'
					AND (T.dp_table = 'RESPFIT'
						OR T.dp_table = 'EXM_Clearance')
			) A
		) WOL ON WOL.WO_No = WOH.No_
	INNER JOIN
		(
			SELECT	DISTINCT A.WO_No
					, A.TEST_DTE
					, A.OHS_NAME
					, B.UNIT
					, A.ScreeningTimes
			FROM
			(			
				SELECT	DISTINCT T.[Work Order No_] AS WO_No
						, T.Date				AS TEST_DTE
						, STUFF(
								(	SELECT DISTINCT ', ' + Description
									FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry]
									WHERE [Work Order No_] = T.[Work Order No_] 
										AND Type = T.Type
										AND Purpose = T.Purpose
									FOR XML PATH('')),1,1,''
								) AS OHS_NAME
						, STUFF(
								(	SELECT DISTINCT '; ' + CONVERT(VARCHAR(5), screening_start, 108) + '-' + CONVERT(VARCHAR(5), screening_stop, 108)
									FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry]
									WHERE [Work Order No_] = T.[Work Order No_] 
										AND Type = T.Type
										AND Purpose = T.Purpose
									FOR XML PATH('')),1,1,''
								) AS ScreeningTimes
				FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] T
				WHERE Type = 1
					AND Purpose = 'SHIFT'
			) A
			LEFT OUTER JOIN
				(
					SELECT	DISTINCT [Work Order No_] AS WO_No
							, T.Date				AS TEST_DTE
							, No_ AS UNIT
					FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] T
					WHERE Type = 2
						AND Purpose = 'SHIFT'
				) B ON B.WO_No = A.WO_No
					AND B.TEST_DTE = A.TEST_DTE
		) RF ON RF.WO_No = WOH.No_
WHERE WOH.[Service Start Date] >= @PARM_START AND WOH.[Service End Date] <= @PARM_STOP
	AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'CLOSED')
ORDER BY RF.TEST_DTE
		, RF.UNIT
		

--select *
--from EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
--WHERE WOH.[Service Start Date] >= '1/17/2016' AND WOH.[Service End Date] <= '1/23/2016'
--	and woh.NUT_program = 1

--select *
--FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] T
--where [Work Order No_] = '355047'
								  