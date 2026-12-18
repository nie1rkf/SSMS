DECLARE @PARM_CLIENTID	VARCHAR(12)
SET @PARM_CLIENTID = '110697'

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	ORG2_ID			VARCHAR(20)
	, DIV_NO		VARCHAR(20)
	, ORG_ID		VARCHAR(20)
	, ORG_NAME		VARCHAR(50)
	, Contact_No	VARCHAR(20)
	, E_Mail		VARCHAR(256)
)

INSERT INTO #TBL_TEMP
	SELECT	CUS.company_no AS ORG2_ID
			, SUBSTRING(C.hierarchy_parent, CHARINDEX('Z', C.hierarchy_parent) + 1, 6) AS DIV_No
			, CUS.No_		AS ORG_ID
			, CUS.Name		AS ORG_NAME
			, CON.No_		AS Contact_No
			, LTRIM(RTRIM(COALESCE(NULLIF(CON.[E-Mail], ''), '')))	AS E_Mail
	FROM EXM_NAVISION.dbo.Examinetics$Customer CUS
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Report-To Contact No_]
															AND CON.Inactive = 0
		INNER JOIN dbo.EXM_CustomerHierarchy3 H ON H.ORG_ID = CUS.No_ COLLATE Latin1_General_100_CI_AS
	WHERE CUS.company_no = @PARM_CLIENTID
		AND CUS.Inactive = 0
		AND CUS.[Report-To Contact No_] < > ''

	UNION ALL
	SELECT	CUS.company_no AS ORG2_ID
			, SUBSTRING(C.hierarchy_parent, CHARINDEX('Z', C.hierarchy_parent) + 1, 6) AS DIV_No
			, CUS.No_		AS ORG_ID
			, CUS.Name		AS ORG_NAME
			, CON.No_		AS Contact_No
			, LTRIM(RTRIM(COALESCE(NULLIF(CON.[E-Mail], ''), '')))	AS E_Mail
	FROM EXM_NAVISION.dbo.Examinetics$Customer CUS
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
															AND CON.Inactive = 0
		INNER JOIN dbo.EXM_CustomerHierarchy3 H ON H.ORG_ID = CUS.No_ COLLATE Latin1_General_100_CI_AS
	WHERE CUS.company_no = @PARM_CLIENTID
		AND CUS.Inactive = 0
		AND CUS.[Report-To Contact No_] < > ''


IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	ORG2_ID			VARCHAR(20)
	, DIV_NO		VARCHAR(20)
	, DIV_NAME		VARCHAR(50)
	, EMAIL_LIST	VARCHAR(8000)
	, ORG_LIST		VARCHAR(8000)
)

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT T.ORG2_ID
			, T.DIV_NO
			, DIV.ORG_NAME AS DIV_NAME
			, STUFF((	SELECT DISTINCT ';' + E_Mail
						FROM #TBL_TEMP
						WHERE DIV_NO = T.DIV_NO
						FOR XML PATH('')),1,1,''
					) AS EMAIL_LIST
			, STUFF((	SELECT DISTINCT ',' + ORG_ID
						FROM #TBL_TEMP
						WHERE DIV_NO = T.DIV_NO
						FOR XML PATH('')),1,1,''
					) AS ORG_LIST
	FROM #TBL_TEMP T
		INNER JOIN dbo.EXM_ORGINFO DIV ON DIV.ORG_ID = T.DIV_NO

SELECT	ORG2_ID
		, DIV_NO		
		, DIV_NAME	
		, 'Shift Followup Report for ' + DIV_NAME AS EMAIL_SUBJECT
		, 'Please use the Shift Follow-up report for retesting of STS REC/STS cases only.' + CHAR(10)
			+ 'Regarding confirmed REC/STS cases after retesting - Company procedures remain the same regarding follow-up of potential confirmed recordable shifts.' + CHAR(10)
			+ 'SOMA/Dr. Blume will review the REC cases during the year and will communicate the final determination at the completion of the review.' + CHAR(10)
			+ 'Any confirmed recordable cases at the conclusion of the review process will be communicated directly to HR.' + CHAR(10)
			+ 'There is no need to submit the Examinetics Recordable Shift Questionnaire unless requested by SOMA.' AS EMAIL_COMMENT
		, EMAIL_LIST
		, ORG_ID_LIST
FROM
(
	SELECT	DISTINCT ORG2_ID
			, DIV_NO
			, DIV_NAME
			, EMAIL_LIST
			, STUFF((	SELECT ',' + ORG_LIST
						FROM #TBL_FINAL
						WHERE DIV_NO = T.DIV_NO
							AND EMAIL_LIST = T.EMAIL_LIST
						FOR XML PATH('')),1,1,''
					) AS ORG_ID_LIST

	FROM #TBL_FINAL T
) X
