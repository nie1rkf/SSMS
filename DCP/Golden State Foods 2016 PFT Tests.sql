SELECT	X.EMPLOYEE_ID AS XID
		, P.SECOND_ID AS EID
		, P.LAST_NAME
		, P.FIRST_NAME		
		, X.WO_No
		, X.TEST_DATETIME
		, MAX(X.[Race Correction])		AS [Race Correction]
		, MAX(X.[Protocol])				AS [Protocol]
		, MAX(X.[% of FVC])				AS [% of FVC]
		, MAX(X.[% of predicted FEV1])	AS [% of predicted FEV1]
		, MAX(X.[FEV 1 Predicted])		AS [FEV 1 Predicted]
		, MAX(X.[Fev1])					AS [Fev1]
		, MAX(X.[% of predicted FVC])	AS [% of predicted FVC]
		, MAX(X.[FVC Predicted])		AS [FVC Predicted]
		, MAX(X.[FVC]	)				AS [FVC]
		, MAX(X.[% of predicted FEF 2])	AS [% of predicted FEF 2]
		, MAX(X.[FEF 2 Predicted])		AS [FEF 2 Predicted]
		, MAX(X.[FEF 25-75])			AS [FEF 25-75]
FROM
(
	SELECT	EMPLOYEE_ID
			, WO_No
			, TEST_DATETIME
			, [FEV_1_PercentFVC]			 AS [% of FVC]
			, [FEF_25_75_PercentPredicted]	 AS [% of predicted FEF 2]
			, [FEV_1_PercentPredicted]		 AS [% of predicted FEV1]
			, [FVC_PercentPredicted]		 AS [% of predicted FVC]
			, [FEF_25_75_Reported]			 AS [FEF 25-75]
			, [FEV_1_Reported]				 AS [Fev1]
			, [FVC_Reported]				 AS [FVC]
			, [FEF_25_75_Predicted]			 AS [FEF 2 Predicted]
			, [FEV_1_Predicted]				 AS [FEV 1 Predicted]
			, [FVC_Predicted]				 AS [FVC Predicted]
			, [PREDICT_METHOD]				 AS [Protocol]
			, [N0]							 AS [Race Correction]
	FROM
	(
		SELECT	EMPLOYEE_ID
				, EVENT_ID AS WO_No
				, TEST_DATE + TEST_TIME AS TEST_DATETIME
				, TEST_GROUP
				, TEST_ID
				, TEST_NAME
				, TEST_RESULT_PRINT
				, UNIT_ID
		FROM dbo.EXM_SPIROMETRY
		WHERE ORG2_ID = '102754'
			AND YEAR(TEST_DATE) = 2016
	) T
	PIVOT
	( MAX(TEST_RESULT_PRINT) FOR TEST_ID IN ([FEF_25_75_PercentPredicted]
											, [FEF_25_75_Predicted]
											, [FEF_25_75_Reported]
											, [FEV_1_PercentFVC]
											, [FEV_1_PercentPredicted]
											, [FEV_1_Predicted]
											, [FEV_1_Reported]
											, [FVC_PercentPredicted]
											, [FVC_Predicted]
											, [FVC_Reported]
											, [N0]
											, [PREDICT_METHOD])) AS P

) X
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
GROUP BY X.EMPLOYEE_ID
		, P.SECOND_ID
		, P.LAST_NAME
		, P.FIRST_NAME		
		, X.WO_No
		, X.TEST_DATETIME
ORDER BY P.LAST_NAME
		, P.FIRST_NAME
		, X.TEST_DATETIME

--SELECT DISTINCT TEST_ID, TEST_NAME
--FROM dbo.EXM_SPIROMETRY
--WHERE ORG2_ID = '102754'
--	AND YEAR(TEST_DATE) = 2016
--	AND EMPLOYEE_ID = '15749868'
