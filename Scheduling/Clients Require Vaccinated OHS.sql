DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_OPEN	VARCHAR(20)

SET @PARM_START = '12/1/2021'
SET @PARM_STOP = '2/1/2022'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No					VARCHAR(20)
	, CSC					VARCHAR(65)
	, Company_No			VARCHAR(20)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, Service_Start_Date	DATETIME
	, WO_Status				VARCHAR(20)
	, Unit_No				VARCHAR(200)
	, OHS					VARCHAR(800)
)

INSERT INTO #TBL_TEMP
	SELECT	WO_No
			, CSC
			, Company_No
			, Company_Name
			, Customer_No
			, Customer_Name
			, Service_Start_Date
			, WO_Status
			, CASE WHEN NUT_program = 1 THEN 'NUT' ELSE Unit_No END AS Unit_No
			, OHS
			--, Cust_Comments
			--, WO_Comments
	FROM
	(
		SELECT	WOH.No_ AS WO_No
				, WOH.[Account Administrator] AS CSC
				, C.[Company No_] AS Company_No
				, C.[Company Name] AS Company_Name
				, WOH.[Customer No_] AS Customer_No
				, WOH.[Customer Name] AS Customer_Name
				, WOH.[Service Start Date] AS Service_Start_Date
				, WOH.NUT_program
				, S.WO_Status
				, STUFF((	SELECT DISTINCT CHAR(10) + LTRIM(RTRIM(No_))
							FROM dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = WOH.No_
								AND Type = 2
								AND Purpose = 'SHIFT'
								AND No_ <> ''
							FOR XML PATH('')),1,1,''
						) AS Unit_No
				, STUFF((	SELECT DISTINCT CHAR(10) + LTRIM(RTRIM(Description))
							FROM dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = WOH.No_
								AND Type = 1
								AND Purpose = 'SHIFT'
								AND No_ <> ''
							FOR XML PATH('')),1,1,''
						) AS OHS
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type = 'AUDIO'
			AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
			AND ((S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'OPEN')
				OR (S.WO_Status NOT IN  ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'BOOKED')
				OR @PARM_OPEN IS NULL)
			AND C.[Company No_] NOT IN ('100001')
			--AND C.[Company No_] = '112151'
	) X

SELECT *
FROM
(
	SELECT T.*
			, COALESCE((SELECT TOP 1 Comment COLLATE Latin1_General_100_CI_AS FROM MIS_Reports.dbo.uf_NAV_WO_CustomerComments (T.WO_No, 'ALL') wHERE CHARINDEX('VACC', Comment) > 0), WO_COMM.Comment) AS Comment

	FROM #TBL_TEMP T
		LEFT OUTER JOIN
			(
				SELECT	TOP 1 [Document No_] AS WO_No
						, Comment
				FROM dbo.[Examinetics$Work Order Comment]
				WHERE Code = 'CRM' 
					AND Inactive = 0
					AND CHARINDEX('vacc', Comment) > 0
			) WO_COMM ON WO_COMM.WO_No = T.WO_No COLLATE Latin1_General_100_CI_AS
) X
WHERE Comment IS NOT NULL
ORDER BY CSC
		, Service_Start_Date