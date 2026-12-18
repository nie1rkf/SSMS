IF OBJECT_ID('tempdb..#TBL_HEARING') IS NOT NULL
    DROP TABLE #TBL_HEARING

CREATE TABLE #TBL_HEARING
(
	ORG2_ID			VARCHAR(12)
	, ORG2_NAME		VARCHAR(50)
	, ORG9_ID		VARCHAR(12)
	, ORG9_NAME		VARCHAR(50)
	, BATCH_ID		VARCHAR(20)
	, EMPLOYEE_ID	VARCHAR(25)
	, TEST_DATE		DATETIME
	, TEST_TYPE		VARCHAR(10)
	, Left_PR		BIT
	, Right_PR		BIT
	, Source_Type	VARCHAR(20)
	, Source_Detail	VARCHAR(100)
)

INSERT INTO #TBL_HEARING
	SELECT	ORG2_ID
			, ORG2_NAME
			, ORG9_ID
			, ORG9_NAME
			, BATCH_ID
			, EMPLOYEE_ID
			, TEST_DATE
			, TEST_TYPE
			, Left_PR
			, Right_PR
			, Source_Type
			, Source_Detail
	FROM
	(
		SELECT	H.ORG2_ID
				, O2.ORG_NAME AS ORG2_NAME
				, H.ORG9_ID
				, O9.ORG_NAME AS ORG9_NAME
				, H.BATCH_ID
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.TEST_DATE + H.TEST_TIME) AS ROWNO
				, H.EMPLOYEE_ID
				, H.TEST_DATE
				, H.TEST_TYPE
				, EH.Left_PR
				, EH.Right_PR
				, B.Source_Type
				, B.Source_Detail
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND EH.TEST_DATE = H.TEST_DATE
										AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE H.ORG2_ID = '103984'
			AND YEAR(H.TEST_DATE) = 2015
			--AND CONVERT(INT, EH.Left_PR) + CONVERT(INT, EH.Right_PR) > 0
			--AND B.Source_Type = 'CLIENT'
	) T
	WHERE ROWNO = 1

--select * from #TBL_HEARING where EMPLOYEE_ID = '15283370'

SELECT	ORG2_ID
		, ORG2_NAME
		, ORG9_ID
		, ORG9_NAME
		, MONTH(TEST_DATE) AS TEST_MONTH
		, COUNT(EMPLOYEE_ID) AS CT
--select *
FROM #TBL_HEARING T
	INNER JOIN
		(
			SELECT	E.Table_Ref AS TestType
					, S.CreatedDateTime AS CurrentStateDateTime
					, S.BaseStateID
					, S.BaseStateName
					, E.Batch_ID
			FROM dbo.EXMFLW_Entities E
				INNER JOIN
				(
					SELECT	EntityID
							, CreatedDateTime
							, BaseStateID
							, BaseStateName
					FROM
					(
						SELECT	ESH.EntityID
								, ESH.CreatedDateTime
								, BS.ID AS BaseStateID
								, BS.Name AS BaseStateName
								, ROW_NUMBER() OVER (PARTITION BY ESH.EntityID ORDER BY ESH.CreatedDateTime DESC) AS CurrentState
						FROM dbo.EXMFLW_EntityStateHistory ESH
							INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
							INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
					) Y
					WHERE Y.CurrentState = 1
				--		AND Y.BaseStateID <> 33
				) S ON S.EntityID = E.ID
			WHERE E.Table_Ref = 'HEARING'
				AND S.BaseStateID IN (33)
		) X ON X.Batch_ID = T.BATCH_ID
WHERE YEAR(CurrentStateDateTime) = 2016
	AND MONTH(CurrentStateDateTime) = 1
	AND Source_Type = 'CLIENT'
	AND Source_Detail NOT LIKE 'XMPORTAL%'
	AND CONVERT(INT, Left_PR) + CONVERT(INT, Right_PR) > 0
GROUP BY ORG2_ID
		, ORG2_NAME
		, ORG9_ID
		, ORG9_NAME
		, MONTH(TEST_DATE)
ORDER BY ORG9_NAME
		, MONTH(TEST_DATE)			

	
	
	
	
									
