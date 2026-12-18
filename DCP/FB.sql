SELECT *
		, CASE WHEN Table_Ref = 'HEARING' THEN DATEDIFF(DAY, EOH_StartDate, Hearing_Date) END AS Hearing_Days
		, CASE WHEN Table_Ref = 'QUESTIONNAIRE' THEN DATEDIFF(DAY, EOH_StartDate, Questionnaire_Date) END AS Questionnaire_Days
FROM
(
SELECT	B.WO_No
		, B.BATCH_ID
		, E.Table_Ref
		, EOH.OwnerDateTime AS EOH_StartDate
		, LEAD(EOH.OwnerDateTime) OVER (PARTITION BY EOH.EntityID ORDER BY EOH.OwnerDateTime) AS EOH_EndDate
		, CASE WHEN E.Table_Ref = 'HEARING' THEN COALESCE(B.Hearing_Date_Keyed, B.Hearing_Date_Imported) END AS Hearing_Date
		, CASE WHEN E.Table_Ref = 'HEARING' THEN COALESCE(B.Hearing_Tests_Keyed, B.Hearing_Tests_Imported) END AS BATCH_Hearing_Tests
		, CASE WHEN E.Table_Ref = 'HEARING' THEN COALESCE(H.TEST_CT, 0) END AS DP_HEARING_CT
		, CASE WHEN E.Table_Ref = 'QUESTIONNAIRE' THEN COALESCE(B.Questionnaire_Date_Keyed, B.Questionnaire_Date_Imported) END AS Questionnaire_Date
		, CASE WHEN E.Table_Ref = 'QUESTIONNAIRE' THEN COALESCE(B.Questionnaire_Tests_Keyed, B.Questionnaire_Tests_Imported) END AS BATCH_Questionnaire_Tests
		, CASE WHEN E.Table_Ref = 'QUESTIONNAIRE' THEN COALESCE(Q.TEST_CT, 0) END AS DP_QUEST_CT
FROM BATCH B
	INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
									AND E.EntityTypeID <> 1
	INNER JOIN 
		(
			SELECT EntityID
					, MIN(OwnerDateTime) AS OwnerDateTime
			FROM dbo.EXMFLW_EntityOwnershipHistory 
			WHERE OwnerUserAccountID = 52
			GROUP BY EntityID
		) EOH ON EOH.EntityID = E.ID
	LEFT OUTER JOIN
		(
			SELECT BATCH_ID
					, COUNT(*) AS TEST_CT
			FROM HEARING
			GROUP BY BATCH_ID
		) H ON H.BATCH_ID = B.BATCH_ID
	LEFT OUTER JOIN
		(
			SELECT BATCH_ID
					, COUNT(*) AS TEST_CT
			FROM QUESTIONNAIRE
			GROUP BY BATCH_ID
		) Q ON Q.BATCH_ID = B.BATCH_ID
					

WHERE EOH.OwnerDateTime BETWEEN '7/1/2017' AND '7/12/2017'
	--and E.Table_Ref = 'HEARING'
	--AND B.BATCH_ID = '4466994'
) A
ORDER BY convert(datetime, convert(date, EOH_StartDate))
		, BATCH_ID
--select *
--from dbo.EXMFLW_Entities
--where Batch_ID = '4466994'
--select *
--FROM dbo.EXMFLW_EntityOwnershipHistory
--where EntityID in (376570)
--and OwnerUserAccountID = 52

----select *
----from dbo.EXMFLW_UserAccounts
