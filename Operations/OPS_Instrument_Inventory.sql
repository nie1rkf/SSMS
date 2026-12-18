SELECT	I.INSTRUMENT_TYPE
		, I.SERIAL_NUMBER
		, B.WO_No
		, C.[Company No_]		AS Company_No
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, COALESCE(NULLIF(WOH.[Service Address] + ', ', ', '), '') + COALESCE(NULLIF(WOH.[Service State] + ' ', ' '), '') + COALESCE(WOH.[Service Post Code], '') AS Customer_Address
		, R.START_DATE + R.START_TIME AS TEST_DATETIME
		, CASE WHEN UNIT.UnitNo IS NULL AND  WOH.NUT_program = 1 THEN 'NUT' ELSE UNIT.UnitNo END AS UnitNo
		, OHS.OHS_Names
FROM dbo.INSTRUMENT I
	LEFT OUTER JOIN dbo.RESPFIT R 
		INNER JOIN
			(
				SELECT	INSTRUMENT_ID
						, MAX(START_DATE + START_TIME) AS MAX_TEST_DATETIME
				FROM dbo.RESPFIT
				--WHERE START_DATE > '1/1/2016'
				WHERE INSTRUMENT_ID IS NOT NULL
				GROUP BY INSTRUMENT_ID
			) T ON T.INSTRUMENT_ID = R.INSTRUMENT_ID
				AND T.MAX_TEST_DATETIME = R.START_DATE + R.START_TIME
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
			LEFT OUTER JOIN 
				(
					SELECT	DISTINCT [Work Order No_]
							, STUFF(
									(	SELECT DISTINCT ', ' + No_
										FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] B
										WHERE B.[Work Order No_] = A.[Work Order No_]
											AND Type = A.Type
											AND Purpose = A.Purpose
										FOR XML PATH('')),1,1,''
									) AS UnitNo
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] A
					WHERE Type = 2
						AND Purpose = 'SHIFT'
				) UNIT ON UNIT.[Work Order No_] = WOH.No_
			LEFT OUTER JOIN 
				(
					SELECT	DISTINCT [Work Order No_]
							, STUFF(
									(	SELECT DISTINCT ', ' + Description
										FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
										WHERE [Work Order No_] = A.[Work Order No_]
											AND Type = A.Type
											AND Purpose = A.Purpose
										FOR XML PATH('')),1,1,''
									) AS OHS_Names
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] A
					WHERE Type = 1
						AND Purpose = 'SHIFT'
				) OHS ON OHS.[Work Order No_] = WOH.No_
			ON WOH.No_ = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		ON R.INSTRUMENT_ID = I.INSTRUMENT_ID
WHERE I.MASTER_FORM_ID = 'RespiratFit'
	AND SERIAL_NUMBER NOT IN ('', '1234', '123456', '555555')
	AND SERIAL_NUMBER NOT LIKE '**%'
ORDER BY SERIAL_NUMBER