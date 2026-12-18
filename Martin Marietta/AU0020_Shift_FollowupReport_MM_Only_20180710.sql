IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	DIV_NO			VARCHAR(20)
	, DIST_No		VARCHAR(20)
	, ORG_ID		VARCHAR(20)
	, ORG_NAME		VARCHAR(50)
	, Contact_No	VARCHAR(20)
	, E_Mail		VARCHAR(256)
)

INSERT INTO #TBL_TEMP
	SELECT	SUBSTRING(C.hierarchy_parent, CHARINDEX('Z', C.hierarchy_parent) + 1, 6) AS DIV_No
			, SUBSTRING(C.hierarchy_parent, CHARINDEX('Z', C.hierarchy_parent, CHARINDEX('Z', C.hierarchy_parent) + 1) + 1, 6) AS DIST_No
			, CUS.No_		AS ORG_ID
			, CUS.Name		AS ORG_NAME
			, CON.No_		AS Contact_No
			, LTRIM(RTRIM(COALESCE(NULLIF(CON.[E-Mail], ''), '')))	AS E_Mail
	FROM EXM_NAVISION.dbo.Examinetics$Customer CUS
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Report-To Contact No_]
															AND CON.Inactive = 0
		INNER JOIN dbo.EXM_CustomerHierarchy3 H ON H.ORG_ID = CUS.No_ COLLATE Latin1_General_100_CI_AS
	WHERE CUS.company_no = '100813'
		AND CUS.Inactive = 0
		AND CUS.[Report-To Contact No_] < > ''

	UNION ALL
	SELECT	SUBSTRING(C.hierarchy_parent, CHARINDEX('Z', C.hierarchy_parent) + 1, 6) AS DIV_No
			, SUBSTRING(C.hierarchy_parent, CHARINDEX('Z', C.hierarchy_parent, CHARINDEX('Z', C.hierarchy_parent) + 1) + 1, 6) AS DIST_No
			, CUS.No_		AS ORG_ID
			, CUS.Name		AS ORG_NAME
			, CON.No_		AS Contact_No
			, LTRIM(RTRIM(COALESCE(NULLIF(CON.[E-Mail], ''), '')))	AS E_Mail
	FROM EXM_NAVISION.dbo.Examinetics$Customer CUS
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
															AND CON.Inactive = 0
		INNER JOIN dbo.EXM_CustomerHierarchy3 H ON H.ORG_ID = CUS.No_ COLLATE Latin1_General_100_CI_AS
	WHERE CUS.company_no = '100813'
		AND CUS.Inactive = 0
		AND CUS.[Report-To Contact No_] < > ''


IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	DIV_NO			VARCHAR(20)
	, DIV_NAME		VARCHAR(50)
	, DIST_No		VARCHAR(20)
	, DIST_Name		VARCHAR(50)
	, EMAIL_LIST	VARCHAR(8000)
	, ORG_LIST		VARCHAR(8000)
)

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT T.DIV_NO
			, DIV.ORG_NAME AS DIV_NAME
			, T.DIST_No
			, DIST.ORG_NAME AS DIST_Name
			, STUFF((	SELECT DISTINCT ';' + E_Mail
						FROM #TBL_TEMP
						WHERE DIV_NO = T.DIV_NO
							AND DIST_No = T.DIST_No
						FOR XML PATH('')),1,1,''
					) AS EMAIL_LIST
			, STUFF((	SELECT DISTINCT ',' + ORG_ID
						FROM #TBL_TEMP
						WHERE DIV_NO = T.DIV_NO
							AND DIST_No = T.DIST_No
						FOR XML PATH('')),1,1,''
					) AS ORG_LIST
	FROM #TBL_TEMP T
		INNER JOIN dbo.EXM_ORGINFO DIV ON DIV.ORG_ID = T.DIV_NO
		INNER JOIN dbo.EXM_ORGINFO DIST ON DIST.ORG_ID = T.DIST_No


SELECT	DIV_NO		
		, DIV_NAME	
		, 'Shift Followup Report for ' + DIV_NAME + ' - District(s) ' + DIST_NAME_LIST AS EMAIL_SUBJECT
		, 'Please use the Shift Follow-up report for retesting of STS REC/STS cases only.' + CHAR(10)
			+ 'Regarding confirmed REC/STS cases after retesting - Company procedures remain the same regarding follow-up of potential confirmed recordable shifts.' + CHAR(10)
			+ 'SOMA/Dr. Blume will review the REC cases during the year and will communicate the final determination at the completion of the review.' + CHAR(10)
			+ 'Any confirmed recordable cases at the conclusion of the review process will be communicated directly to HR.' + CHAR(10)
			+ 'There is no need to submit the Examinetics Recordable Shift Questionnaire unless requested by SOMA.' AS EMAIL_COMMENT
		, EMAIL_LIST
		, DIST_NAME_LIST
		, ORG_ID_LIST
FROM
(
	SELECT	DISTINCT DIV_NO
			, DIV_NAME
			, EMAIL_LIST
			, STUFF((	SELECT DISTINCT ', ' + LTRIM(RTRIM(DIST_Name))
						FROM #TBL_FINAL
						WHERE DIV_NO = T.DIV_NO
							AND EMAIL_LIST = T.EMAIL_LIST
						FOR XML PATH('')),1,1,''
					) AS DIST_NAME_LIST
			, STUFF((	SELECT ',' + ORG_LIST
						FROM #TBL_FINAL
						WHERE DIV_NO = T.DIV_NO
							AND EMAIL_LIST = T.EMAIL_LIST
						FOR XML PATH('')),1,1,''
					) AS ORG_ID_LIST

	FROM #TBL_FINAL T
) X
