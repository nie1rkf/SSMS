
DECLARE @PARM_START AS DATETIME
DECLARE @PARM_STOP AS DATETIME

SET @PARM_START = '1/1/2014'
SET @PARM_STOP = GETDATE()

DECLARE @TBL_FINAL TABLE 
(
	DTE				DATETIME
	, A_CLIENT		INT
	, A_ONLINE		INT
	, A_OTHER		INT
	, A_UNIT		INT
	, A_THIRD_PARTY	INT
	, B_CLIENT		INT
	, B_ONLINE		INT
	, B_OTHER		INT
	, B_UNIT		INT
	, B_THIRD_PARTY	INT
	, C_CLIENT		INT
	, C_ONLINE		INT
	, C_OTHER		INT
	, C_UNIT		INT
	, C_THIRD_PARTY	INT
)

;
WITH CTE
AS
(
	SELECT DATEADD(DAY, DATEDIFF(DAY, 0, @PARM_STOP) - DATEDIFF(DAY, @PARM_START, @PARM_STOP), 0) AS DTE
	
	UNION ALL
	SELECT DATEADD(DAY, 1, DTE)
	FROM CTE
	WHERE DATEADD(DAY, 1, DTE) <= @PARM_STOP
)

INSERT INTO @TBL_FINAL
	SELECT	DTE
			, 0
			, 0
			, 0
			, 0
			, 0 
			, 0
			, 0
			, 0
			, 0
			, 0 
			, 0
			, 0
			, 0
			, 0
			, 0 
	FROM CTE

--SELECT * FROM @TBL_FINAL

DECLARE @TBL_NO_WOno AS TABLE 
(
	DTE				DATETIME
	, A_CLIENT		INT
	, A_ONLINE		INT
	, A_OTHER		INT
	, A_UNIT		INT
	, A_THIRD_PARTY	INT
)

INSERT INTO @TBL_NO_WOno
	SELECT	T.STOP
			, SUM(CASE WHEN T.Source_Type = 'CLIENT'	THEN 1 ELSE 0 END) AS A_CLIENT
			, SUM(CASE WHEN T.Source_Type = 'ONLINE'	THEN 1 ELSE 0 END) AS A_ONLINE
			, SUM(CASE WHEN T.Source_Type = 'OTHER'		THEN 1 ELSE 0 END) AS A_OTHER
			, SUM(CASE WHEN T.Source_Type = 'UNIT'		THEN 1 ELSE 0 END) AS A_UNIT
			, SUM(CASE WHEN T.Source_Type = '3RD_PARTY'	THEN 1 ELSE 0 END) AS A_THIRD_PARTY
	FROM
	(
		SELECT	CONVERT(DATETIME, CONVERT(VARCHAR(8), B.STOP, 112)) AS STOP
				, B.Source_Type
		FROM dbo.BATCH B
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = B.Company_No
		WHERE B.Company_No NOT IN ('100001', '102457')
			AND B.STOP IS NOT NULL
			AND B.WO_No IS NULL
			AND B.MOD_USR_NAME NOT IN ('SQL_Importer')
			AND B.Source_Type NOT IN ('ONLINE')
			AND B.Historical <> 1
			AND B.STOP BETWEEN @PARM_START AND @PARM_STOP

	-- Add BNSF entries
	UNION ALL
		SELECT	CONVERT(DATETIME, CONVERT(VARCHAR(8), B.STOP, 112)) AS STOP
				, B.Source_Type
		FROM dbo.BATCH B
		WHERE Company_No = '102457'
			AND STOP IS NOT NULL
			AND WO_No Is Null
			AND MOD_USR_NAME NOT IN ('SQL_Importer')
			AND (SOURCE_DETAIL NOT LIKE 'XMPORTAL%' AND SOURCE_DETAIL NOT LIKE 'BSNF%')
			--AND B.Source_Type NOT IN ('ONLINE')
			AND B.Historical <> 1
			AND B.STOP BETWEEN @PARM_START AND @PARM_STOP
	) T
	GROUP BY STOP

--SELECT * FROM @TBL_NO_WOno

DECLARE @TBL_NO_DCP_DATE AS TABLE 
(
	DTE				DATETIME
	, B_CLIENT		INT
	, B_ONLINE		INT
	, B_OTHER		INT
	, B_UNIT		INT
	, B_THIRD_PARTY	INT
)

INSERT INTO @TBL_NO_DCP_DATE
	SELECT	CONVERT(DATETIME, CONVERT(VARCHAR(8), B.STOP, 112)) AS STOP
			, SUM(CASE WHEN B.Source_Type = 'CLIENT'	THEN 1 ELSE 0 END) AS B_CLIENT		
			, SUM(CASE WHEN B.Source_Type = 'ONLINE'	THEN 1 ELSE 0 END) AS B_ONLINE		
			, SUM(CASE WHEN B.Source_Type = 'OTHER'		THEN 1 ELSE 0 END) AS B_OTHER		
			, SUM(CASE WHEN B.Source_Type = 'UNIT'		THEN 1 ELSE 0 END) AS B_UNIT		
			, SUM(CASE WHEN B.Source_Type = '3RD_PARTY'	THEN 1 ELSE 0 END) AS B_THIRD_PARTY
	FROM dbo.BATCH B
		INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = B.Company_No
	WHERE B.WO_No IS NOT NULL
		AND B.Date_Received_DCP IS NULL
		--AND B.Source_Type NOT IN ('ONLINE')
		AND B.Historical <> 1
		AND B.STOP BETWEEN @PARM_START AND @PARM_STOP
	GROUP BY CONVERT(DATETIME, CONVERT(VARCHAR(8), B.STOP, 112))

--SELECT * FROM @TBL_NO_DCP_DATE



DECLARE @TBL_NO_QC_DATE AS TABLE 
(
	DTE				DATETIME
	, C_CLIENT		INT
	, C_ONLINE		INT
	, C_OTHER		INT
	, C_UNIT		INT
	, C_THIRD_PARTY	INT
)

INSERT INTO @TBL_NO_QC_DATE
	SELECT	T.STOP
			, SUM(CASE WHEN T.Source_Type = 'CLIENT'	THEN 1 ELSE 0 END) AS C_CLIENT		
			, SUM(CASE WHEN T.Source_Type = 'ONLINE'	THEN 1 ELSE 0 END) AS C_ONLINE		
			, SUM(CASE WHEN T.Source_Type = 'OTHER'		THEN 1 ELSE 0 END) AS C_OTHER		
			, SUM(CASE WHEN T.Source_Type = 'UNIT'		THEN 1 ELSE 0 END) AS C_UNIT		
			, SUM(CASE WHEN T.Source_Type = '3RD_PARTY'	THEN 1 ELSE 0 END) AS C_THIRD_PARTY
	FROM
	(
		SELECT	BATCH_ID
				, WO_No
				, B.Source_Type
				, CONVERT(DATETIME, CONVERT(VARCHAR(8), B.START, 112)) AS START
				, CONVERT(DATETIME, CONVERT(VARCHAR(8), B.STOP, 112)) AS STOP
				, COALESCE(Blood_Sample_Tests_Keyed, 0) + COALESCE(Clinic_Visit_Tests_Keyed, 0)
					+ COALESCE(ECG_Tests_Keyed, 0) + COALESCE(Hearing_Tests_Keyed, 0) + + COALESCE(ILOX_Tests_Keyed, 0) 
					+ COALESCE(Immunization_Tests_Keyed, 0) + COALESCE(Questionnaire_Tests_Keyed, 0) + COALESCE(RespFit_Tests_Keyed, 0) 
					+ COALESCE(Spirometry_Tests_Keyed, 0) + COALESCE(Sputum_Sample_Tests_Keyed, 0) + COALESCE(Urine_Sample_Tests_Keyed, 0) 
					+ COALESCE(Vision_Tests_Keyed, 0) + + COALESCE(XRay_Tests_Keyed, 0) + COALESCE(Resp_Clearance_Tests_Keyed, 0) 
					+ COALESCE(Other_Clearance_Tests_Keyed, 0) AS KEY_TESTS
				, COALESCE(Blood_Sample_Tests_Imported, 0) + COALESCE(Clinic_Visit_Tests_Imported, 0)
					+ COALESCE(ECG_Tests_Imported, 0) + COALESCE(Hearing_Tests_Imported, 0) + + COALESCE(ILOX_Tests_Imported, 0) 
					+ COALESCE(Immunization_Tests_Imported, 0) + COALESCE(Questionnaire_Tests_Imported, 0) + COALESCE(RespFit_Tests_Imported, 0) 
					+ COALESCE(Spirometry_Tests_Imported, 0) + COALESCE(Sputum_Sample_Tests_Imported, 0) + COALESCE(Urine_Sample_Tests_Imported, 0) 
					+ COALESCE(Vision_Tests_Imported, 0) + + COALESCE(XRay_Tests_Imported, 0) + COALESCE(Resp_Clearance_Tests_Imported, 0) 
					+ COALESCE(Other_Clearance_Tests_Imported, 0) AS IMPORTED_TESTS
				, CASE WHEN Blood_Sample_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Blood_Sample_Date_QC_Completed
				, CASE WHEN Clinic_Visit_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Clinic_Visit_Date_QC_Completed
				, CASE WHEN ECG_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS ECG_Date_QC_Completed
				, CASE WHEN Hearing_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Hearing_Date_QC_Completed
				, CASE WHEN ILOX_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS ILOX_Date_QC_Completed
				, CASE WHEN Immunization_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Immunization_Date_QC_Completed
				, CASE WHEN Questionnaire_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Questionnaire_Date_QC_Completed
				, CASE WHEN RespFit_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS RespFit_Date_QC_Completed
				, CASE WHEN Spirometry_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Spirometry_Date_QC_Completed
				, CASE WHEN Sputum_Sample_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Sputum_Sample_Date_QC_Completed
				, CASE WHEN Urine_Sample_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Urine_Sample_Date_QC_Completed
				, CASE WHEN XRay_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS XRay_Date_QC_Completed
				, CASE WHEN Vision_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Vision_Date_QC_Completed
		FROM dbo.BATCH B
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = B.Company_No
		WHERE B.STOP BETWEEN @PARM_START AND @PARM_STOP
			--AND B.Source_Type NOT IN ('ONLINE')
			AND B.Historical <> 1
	) T
	WHERE T.KEY_TESTS + T.IMPORTED_TESTS > 0
		AND T.Blood_Sample_Date_QC_Completed
			+ T.Clinic_Visit_Date_QC_Completed
			+ T.ECG_Date_QC_Completed
			+ T.Hearing_Date_QC_Completed
			+ T.ILOX_Date_QC_Completed
			+ T.Immunization_Date_QC_Completed
			+ T.Questionnaire_Date_QC_Completed
			+ T.RespFit_Date_QC_Completed
			+ T.Spirometry_Date_QC_Completed
			+ T.Sputum_Sample_Date_QC_Completed
			+ T.Urine_Sample_Date_QC_Completed
			+ T.XRay_Date_QC_Completed
			+ T.Vision_Date_QC_Completed = 0
	GROUP BY T.STOP

--SELECT * FROM @TBL_NO_QC_DATE

UPDATE T
SET T.A_CLIENT			= A.A_CLIENT		
	, T.A_ONLINE		= A.A_ONLINE		
	, T.A_OTHER			= A.A_OTHER		
	, T.A_UNIT			= A.A_UNIT		
	, T.A_THIRD_PARTY	= A.A_THIRD_PARTY
FROM @TBL_FINAL T
	INNER JOIN @TBL_NO_WOno A ON A.DTE = T.DTE

UPDATE T
SET	T.B_CLIENT			= A.B_CLIENT		
	, T.B_ONLINE		= A.B_ONLINE		
	, T.B_OTHER			= A.B_OTHER		
	, T.B_UNIT			= A.B_UNIT		
	, T.B_THIRD_PARTY	= A.B_THIRD_PARTY
FROM @TBL_FINAL T
	INNER JOIN @TBL_NO_DCP_DATE A ON A.DTE = T.DTE

UPDATE T
SET	T.C_CLIENT			= A.C_CLIENT		
	, T.C_ONLINE		= A.C_ONLINE		
	, T.C_OTHER			= A.C_OTHER		
	, T.C_UNIT			= A.C_UNIT		
	, T.C_THIRD_PARTY	= A.C_THIRD_PARTY
FROM @TBL_FINAL T
	INNER JOIN @TBL_NO_QC_DATE A ON A.DTE = T.DTE

SELECT * 
FROM @TBL_FINAL
WHERE A_CLIENT + A_ONLINE + A_OTHER + A_UNIT + A_THIRD_PARTY
	  + B_CLIENT + B_ONLINE + B_OTHER + B_UNIT + B_THIRD_PARTY
	  + C_CLIENT + C_ONLINE + C_OTHER + C_UNIT + C_THIRD_PARTY > 0