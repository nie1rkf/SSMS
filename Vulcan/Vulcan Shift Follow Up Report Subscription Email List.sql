IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	NAV_DIV_NO		VARCHAR(12)
	, NAV_DIV_NAME	VARCHAR(250)
	, EMAIL			VARCHAR(8000)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	NAV_DIV_NO		VARCHAR(12)
	, NAV_DIV_NAME	VARCHAR(250)
	, EMAIL			VARCHAR(8000)
	, ORG_ID_LIST	VARCHAR(8000)
)

INSERT INTO #TBL_TEMP
VALUES	('255192', 'Central', 'Schleej@vmcmail.com')
		, ('255192', 'Central', 'smithls@vmcmail.com')
		, ('255192', 'Central', 'junkermanm@vmcmail.com')
		, ('255192', 'Central', 'huffmanb@vmcmail.com')
		, ('255192', 'Central', 'baugha@vmcmail.com')
		, ('255192', 'Central', 'clemmonsb@vmcmail.com')
		, ('255192', 'Central', 'sherrodj@vmcmail.com')
		, ('248148', 'Mideast', 'creedd@vmcmail.com')
		, ('255193', 'Mountain West', 'morganst@vmcmail.com')
		, ('255193', 'Mountain West', 'ernstr@vmcmail.com')
		, ('255193', 'Mountain West', 'hutshisond@vmcmail.com')
		, ('255193', 'Mountain West', 'watsonl@vmcmail.com')
		, ('255193', 'Mountain West', 'williamsde@vmcmail.com')
		, ('255195', 'Southeast MSHA', 'chidseyt@vmcmail.com')
		, ('255195', 'Southeast MSHA', 'jonestab@vmcmail.com')
		, ('257008', 'Southeast OSHA', 'chidseyt@vmcmail.com')
		, ('257008', 'Southeast OSHA', 'jonestab@vmcmail.com')
		, ('257008', 'Southeast OSHA', 'garciap@vmcmail.com')
		, ('255196', 'Southern Gulf Coast', 'Schleej@vmcmail.com')
		, ('255196', 'Southern Gulf Coast', 'smithl@vcmmail.com')
		, ('255196', 'Southern Gulf Coast', 'junkermanm@vmcmail.com')
		, ('255196', 'Southern Gulf Coast', 'huffmanb@vmcmail.com')
		, ('255196', 'Southern Gulf Coast', 'baugha@vmcmail.com')
		, ('255196', 'Southern Gulf Coast', 'clemmonsb@vmcmail.com')
		, ('255196', 'Southern Gulf Coast', 'sherrodj@vmcmail.com')
		, ('255197', 'Southwest', 'PadalinoT@vmcmail.com')
		, ('255197', 'Southwest', 'clarkc@vmcmail.com')
		, ('255197', 'Southwest', 'ortizb@bmcmail.com')
		, ('255197', 'Southwest', 'schutterm@vmcmail.com')
		, ('255202', 'Western', 'Venturab@vmcmail.com')
		, ('255202', 'Western', 'Mezar@vmcmail.com')

INSERT INTO #TBL_FINAL
	SELECT	NAV_DIV_NO		
			, NAV_DIV_NAME	
			, EMAIL
			, STUFF((	SELECT ',' + ORG_ID
						FROM dbo.EXM_ORGINFO
						WHERE COMPANY = '112936'
							AND NAVISION_PARENT_ORG_ID = T.NAV_DIV_NO
							AND INACTIVE = 0
						FOR XML PATH('')),1,1,''
					) AS ORG_ID_LIST
	FROM #TBL_TEMP T

SELECT	NAV_DIV_NO		
		, NAV_DIV_NAME	
		, 'Shift Followup Report for ' + NAV_DIV_NAME + ' Division' AS EMAIL_SUBJECT
		--, 'Please use the Shift Follow-up report for retesting of STS REC/STS cases only.' + CHAR(10)
		--	+ 'Regarding confirmed REC/STS cases after retesting - Company procedures remain the same regarding follow-up of potential confirmed recordable shifts.' + CHAR(10)
		--	+ 'SOMA/Dr. Blume will review the REC cases during the year and will communicate the final determination at the completion of the review.' + CHAR(10)
		--	+ 'Any confirmed recordable cases at the conclusion of the review process will be communicated directly to HR.' + CHAR(10)
		--	+ 'There is no need to submit the Examinetics Recordable Shift Questionnaire unless requested by SOMA.' AS EMAIL_COMMENT
		, EMAIL_LIST
		, ORG_ID_LIST
FROM
(
	SELECT	DISTINCT NAV_DIV_NO		
			, NAV_DIV_NAME	
			, STUFF((	SELECT ';' + EMAIL
						FROM #TBL_FINAL
						WHERE NAV_DIV_NO = T.NAV_DIV_NO
						FOR XML PATH('')),1,1,''
					) AS EMAIL_LIST
			, STUFF((	SELECT ',' + ORG_ID_LIST
						FROM #TBL_FINAL
						WHERE NAV_DIV_NO = T.NAV_DIV_NO
							AND EMAIL = T.EMAIL
						FOR XML PATH('')),1,1,''
					) AS ORG_ID_LIST

	FROM #TBL_FINAL T
) X
WHERE ORG_ID_LIST IS NOT NULL
ORDER BY NAV_DIV_NAME