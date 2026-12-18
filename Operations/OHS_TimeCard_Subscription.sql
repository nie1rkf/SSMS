DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_OPS_MGR	VARCHAR(80)
DECLARE @PARM_OPS_ASST	VARCHAR(80)

SET @PARM_START	= DATEADD(WEEK, -1, DATEADD(WEEK, DATEDIFF(WEEK, 0, GETDATE()), -1))-- for Sunday
SET @PARM_STOP	= DATEADD(WEEK, DATEDIFF(WEEK, 0, GETDATE()), -2) --for Saturday 


SET	@PARM_OPS_MGR	= 'Anthony.Simpson@examinetics.com'
SET @PARM_OPS_ASST	= 'Chris.Bybee@examinetics.com'

SELECT	R.No_		AS OHS_ID
		, R.Name	AS OHS_NAME
		, R.[Job Title]
		, R.[Resource Group No_]
		, COALESCE(NULLIF(REPLACE(E.[Company E-Mail], 'mailto:', ''), ''), @PARM_OPS_ASST) AS TO_Email
		, CASE WHEN E.[Company E-Mail] IS NULL OR E.[Company E-Mail] = '' THEN @PARM_OPS_MGR END  AS CC_Email
		, @PARM_START AS WeekOf
FROM dbo.Examinetics$Resource R
	LEFT OUTER JOIN dbo.Examinetics$Employee E on E.no_ = R.No_
WHERE R.Blocked = 0
	AND R.placeholder = 0
	AND R.[Resource Group No_] IN ('OHS_AUDIO_CHR', 'OHS_AUDIO_FT', 'OHS_AUDIO_HOURLY', 'OHS_AUDIO_PT', 'OHS_AUDIO_ROT', 'OHS_MD', 'OHS_TEMP', 'OHS_XRAY')
ORDER BY R.Name

