DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_Division		VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

SET @PARM_CLIENTID	= '102457'
--SET @PARM_Division	= '220523'
SET @PARM_START		= '1/1/2010'
SET @PARM_STOP		= '12/31/2015'

SELECT	Service_Year
		, SUM(CT) AS CT
FROM
(
	SELECT	Service_Year
			, WO_No
			, COUNT(DISTINCT Employee_ID) AS CT
	FROM
	(
		SELECT	E.Service_Year
				, E.WO_No
				, R.Employee_ID AS Employee_ID
		FROM dbo.RESPFIT R 
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.Batch_ID
			INNER JOIN
				(
					SELECT	DISTINCT WOH.No_ AS WO_No
							, YEAR(S.Service_Date) AS Service_Year
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
						INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																				AND WOL.No_ IN ('00010', '00024', '5033', '5035', '5036')
																				AND WOL.[No_ Scheduled] > 0
					WHERE C.[Company No_] = @PARM_CLIENTID
						AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
						AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
				) E ON E.WO_No = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS

		UNION ALL
		SELECT	E.Service_Year
				, E.WO_No
				, C.Employee_ID AS Employee_ID
		FROM dbo.EXM_Clearance C 
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
			INNER JOIN
				(
					SELECT	DISTINCT WOH.No_ AS WO_No
							, YEAR(S.Service_Date) AS Service_Year
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
						INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																				AND WOL.No_ IN ('00010', '00024', '5033', '5035', '5036')
																				AND WOL.[No_ Scheduled] > 0
					WHERE C.[Company No_] = @PARM_CLIENTID
						AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
						AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
				) E ON E.WO_No = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
	) A
	GROUP BY Service_Year
			, WO_No
) B
GROUP BY Service_Year

			--SELECT * FROM EXAM_PROD.dbo.Examinetics$panel WHERE panel_no = '00024'
/*
				SELECT	DISTINCT WOH.No_
						, YEAR(S.Service_Date) AS Service_Year
						, S.Service_Date
						, W.WO_Line
						, CASE W.WO_Line
								WHEN '00010'	THEN 'Paper'
								WHEN '00024'	THEN 'OnLine'
								WHEN '5033'		THEN 'LHI'
								WHEN '5035'		THEN 'BNSF'
								WHEN '5036'		THEN 'CHS' END AS Clearance_Type
						, W.RESPFIT_CT
						, W.Clearance_CT
				FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN 
					(
						SELECT	WOL.[Work Order No_] AS WO_No
								, WOL.No_ AS WO_Line
								, D.RESPFIT_CT
								, D1.Clearance_CT
						FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL
							LEFT OUTER JOIN
								(
									SELECT	B.WO_No
											, R.Employee_ID AS RESPFIT_CT
									FROM dbo.RESPFIT R 
										INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.Batch_ID
									--GROUP BY B.WO_No
								) D ON D.WO_No = WOL.[Work Order No_] COLLATE SQL_Latin1_General_CP1_CI_AS
							LEFT OUTER JOIN
								(
									SELECT	B.WO_No
											, C.Employee_ID AS Clearance_CT
									FROM dbo.EXM_Clearance C 
										INNER JOIN dbo.BATCH B ON B.BATCH_ID = c.Batch_ID
									--GROUP BY B.WO_No
								) D1 ON D1.WO_No = WOL.[Work Order No_] COLLATE SQL_Latin1_General_CP1_CI_AS
						WHERE WOL.No_ IN ('00010', '0024', '5033', '5035', '5036')
							AND WOL.[No_ Scheduled] > 0
					) W ON W.WO_No = WOH.No_
				--INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
				--														AND WOL.No_ IN ('00010', '0024', '5033', '5035', '5036')
				--														AND WOL.[No_ Scheduled] > 0
				WHERE C.[Company No_] = @PARM_CLIENTID
					AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
					AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')

*/

--SELECT * FROM BATCH WHERE WO_No = '312091'
--SELECT * FROM RESPFIT WHERE BATCH_ID = '421306'
--SELECT * FROM EXM_Clearance WHERE BATCH_ID = '421306'


					--SELECT	WOL.[Work Order No_] AS WO_No
					--			, WOL.No_ AS WO_Line
					--	FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL
					--	WHERE WOL.No_ IN ('00010', '0024', '5033', '5035', '5036')
					--		AND WOL.[No_ Scheduled] > 0
