SELECT TOP 10 
		NULL					AS [Chart ID]
		, 'part:MR'				AS [Chart ID Type]
		, NULL					AS [Interface]
		, P.SECOND_ID			AS [External ID]
		, PPE.T0 + ' ' + PPE.T1 AS [Mask Type]
		, PPE.T2				AS [Size]
		, T.START_DATE			AS [Fit Test Date]
		, DATEADD(YEAR, 1, T.START_DATE) AS [Expiration Date]
		, CASE WHEN T.OVERALL_EVALUATION = 'T' THEN 'Pass' ELSE 'Fail' END AS [Test Result]
		, NULL					AS [Final Fit Factor]
		, T.TEST_TYPE			AS [Test Type]
		, EXM_OXR.Reviewcomments AS [Comments]
		, NULL					AS [Order ID]
		, NULL					AS [Order Interface]
		, NULL					AS [Order External ID]

/*
select TOP 10	RIGHT(REPLICATE('0', 8) + P.SECOND_ID, 8)	AS [Employee.EmployeeNumber]
		, CONVERT(VARCHAR(10), T.START_DATE, 101)	AS [TestingDate]
		, CONVERT(VARCHAR(5), T.START_TIME, 108)	AS [FitTestTime]
		, T.PPE_ID									AS [Respirator.EquipmentCode]
		, 1											AS [Protocol]
		, O.ORG_NAME								AS [TesterName]
		, CASE WHEN T.TEST_TYPE = 'QNFT' THEN 0 ELSE 1 END AS [FitTestingMethod]
		, PPE.L0									AS [RespiratorSize.Code]
		, CASE WHEN T.OVERALL_EVALUATION = 'T' THEN 0 ELSE 1 END		AS [OverallPassFail]
		, T.QNFT_NORM_BREATHING1										AS [NBFit]
		, CASE WHEN T.TEST_TYPE = 'QLFT' THEN 							
				CASE	WHEN T.QLFT_NORM_BREATHING1 = 'T' THEN 1 			
					WHEN T.QLFT_NORM_BREATHING1 = 'F' THEN 0 END END	AS [NBPassFail]
		, T.QNFT_DEEP_BREATHING											AS [DBFit]
		, CASE WHEN T.TEST_TYPE = 'QLFT' THEN 							
				CASE	WHEN T.QLFT_DEEP_BREATHING = 'T' THEN 1 			
					WHEN T.QLFT_DEEP_BREATHING = 'F' THEN 0	END END		AS [DBPassFail]
		, T.QNFT_TURN_HEAD												AS [SSFit]
		, CASE WHEN T.TEST_TYPE = 'QLFT' THEN 
				CASE	WHEN T.QLFT_TURN_HEAD = 'T' THEN 1 
					WHEN T.QLFT_TURN_HEAD = 'F' THEN 0 END END			AS [SSPassFail]
		, T.QNFT_NOD_HEAD												AS [UDFit]
		, CASE WHEN T.TEST_TYPE = 'QLFT' THEN 
				CASE	WHEN T.QLFT_NOD_HEAD = 'T' THEN 1 
					WHEN T.QLFT_NOD_HEAD = 'F' THEN 0 END END			AS [UDPassFail]
		, T.QNFT_READING												AS [TKFit]
		, CASE WHEN T.TEST_TYPE = 'QLFT' THEN 
				CASE	WHEN T.QLFT_READING = 'T' THEN 1 
					WHEN T.QLFT_READING = 'F' THEN 0 END END			AS [TKPassFail]
		, T.QNFT_GRIMACE												AS [GRMFit]
		, T.QNFT_BENDING												AS [BOVFit]
		, CASE WHEN T.TEST_TYPE = 'QLFT' THEN 
				CASE	WHEN T.QLFT_BENDING = 'T' THEN 1 
					WHEN T.QLFT_BENDING = 'F' THEN 0 END END			AS [BOVPassFail]
		, T.QNFT_NORM_BREATHING2										AS [Nor Bfit]
		, CASE WHEN T.TEST_TYPE = 'QLFT' THEN 
				CASE	WHEN T.QLFT_NORM_BREATHING2 = 'T' THEN 1 
					WHEN T.QLFT_NORM_BREATHING2 = 'F' THEN 0 END END	AS [NorBPassFail]
		, T.QNFT_OVERALL												AS [OverallFitFactor]
		, CASE WHEN T.QLFT_OVERALL = 'T' THEN 1 ELSE 0 END				AS [OverallFitFactor1]
		, 'Source: ' + B.[SOURCE_TYPE]
			+ '|' + 'Record Date: ' +  CONVERT(VARCHAR(10), T.[START_DATE], 101)
			+ '|' + 'Record Time: ' +  CONVERT(VARCHAR(5), T.[START_TIME], 108)
			+ '|' + 'Mask Description: ' + COALESCE(NULLIF(PPE.DESCRIPTION, ''), 'N/A')
			+ '|' + 'Review Comments: ' + COALESCE(NULLIF(EXM_OXR.[REVIEWCOMMENTS], ''), 'N/A') AS [Comments]			--FROM dbo.EXMCDF_Generic_Respiratory T
*/
FROM dbo.RESPFIT T
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
	INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.ORG9_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
	INNER JOIN dbo.PPE ON PPE.PPE_ID = T.PPE_ID
	LEFT OUTER JOIN
		(
			SELECT	EMPLOYEE_ID
					, TEST_DATE
					, TEST_TIME
					, REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE((
						SELECT COALESCE('COMMENT: '+ [Description] + char(13)+char(10), '') as "data()"
						FROM dbo.EXM_OptionsXref X 
							INNER JOIN dbo.EXM_Options O ON O.option_type = X.option_type
													AND O.option_id = X.option_id
						WHERE REF.EMPLOYEE_ID = X.EMPLOYEE_ID
							AND REF.TEST_DATE = X.TEST_DATE
							AND REF.TEST_TIME = X.TEST_TIME
							AND X.table_ref = 'RESPFIT'
							AND O.report_print = 1
						FOR XML PATH (''))
					, '"', '''''') 
					, '&#x0D;', '')
					,'&#x09', CHAR(9))
					,'&#x0A;', '')
					, '&amp;', '&')
					,'&#x18;', '*')
					,'&gt;', '>')
					,'&lt;', '<') AS COMMENTS
			FROM dbo.EXM_OptionsXref REF 
			WHERE REF.table_ref = 'RESPFIT'
			GROUP BY REF.EMPLOYEE_ID, REF.TEST_DATE, REF.TEST_TIME
		) EXM_OXR (EMPLOYEE_ID, TEST_DATE, TEST_TIME, Reviewcomments)
			ON EXM_OXR.EMPLOYEE_ID = T.EMPLOYEE_ID
			AND EXM_OXR.TEST_DATE = T.START_DATE
			AND EXM_OXR.TEST_TIME = T.START_TIME
WHERE T.ORG2_ID = '100692'
ORDER BY START_DATE DESC