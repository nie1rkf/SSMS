DECLARE @PARM_SOURCE	VARCHAR(25)
DECLARE @PARM_COUNTRY	VARCHAR(10)
DECLARE @PARM_STATE		VARCHAR(5)
DECLARE @PARM_NAISC		VARCHAR(10)
DECLARE @PARM_ACTIVE	INT
DECLARE @PARM_MODIFIED_DATE	DATETIME

SET @PARM_SOURCE = 'EXAMINETICS'
--SET @PARM_COUNTRY = 'MEXICO'
SET @PARM_STATE = 'OH'
SET @PARM_NAISC = 2122
SET @PARM_ACTIVE = 0

SELECT	C.[Company No_]		AS Company_No
		, C.[Company Name]	AS Company_Name
		, C.No_				AS Customer_No
		, C.Name			AS Customer_Name
		, C.source			AS SOURCE
		, C.[Address]		AS Customer_Address
		, C.[City]			AS Customer_City
		, C.[County]		AS Customer_State
		, C.[Post Code]		AS Customer_ZipCode
		, T.Site_Contact_No	AS Site_Contact_No
		, T.FNL_NAME		AS FNL_NAME
		, T.FIRST_NAME		AS FIRST_NAME
		, T.PHONE			AS PHONE
		, T.EMAIL			AS EMAIL
		, T.Site_Contact_Date_Modified
		, CASE WHEN @PARM_ACTIVE = 1 THEN C.[Last Date Modified] END AS LAST_DATE
		, C.NAISC_Code
		, CASE WHEN C.NAISC_Code IS NOT NULL THEN LEFT(C.NAISC_Code, 4) END AS CODE
		, N.DESCRIPTION
		, C.[Last Date Modified] AS INACTIVE_DATE
FROM dbo.[Examinetics$Contact] C
	INNER JOIN dbo.Examinetics$Customer CL ON CL.No_ = C.No_
	INNER JOIN dbo.Examinetics$NAICS_Codes N ON N.Code = C.NAISC_Code
	LEFT OUTER JOIN
		(
			SELECT	C.No_ AS Site_Contact_No
					, CASE WHEN S.Description <> '' THEN S.Description + ' ' + C.[Name] ELSE C.[Name] END AS FNL_NAME
					, CASE WHEN COALESCE(CHARINDEX(' ', C.[Name]) - 1, 0) > 0 THEN LEFT(C.[Name], CHARINDEX(' ', C.[Name]) - 1) ELSE '' END AS FIRST_NAME
					, [Phone No_]	AS PHONE
					, [E-Mail]		AS EMAIL
					, C.[Last Date Modified] AS Site_Contact_Date_Modified
			FROM dbo.Examinetics$Contact C
				LEFT OUTER JOIN dbo.Examinetics$Salutation S ON S.Code = C.[Salutation Code]
		) T ON T.Site_Contact_No = CL.[Site Contact No_]
WHERE C.Inactive = @PARM_ACTIVE
	AND (C.source IN (@PARM_SOURCE) OR C.source = '')
	AND C.[Company No_] NOT IN ('100000', '100001', '100007', '111307')
	AND (C.[County] IN (@PARM_STATE) OR (C.[Country Code] = @PARM_COUNTRY AND @PARM_COUNTRY <> 'USA'))
	AND CASE WHEN C.NAISC_Code IS NOT NULL THEN LEFT(C.NAISC_Code, 4) END IN (@PARM_NAISC)
	AND (T.Site_Contact_Date_Modified = @PARM_MODIFIED_DATE OR @PARM_MODIFIED_DATE IS NULL)
ORDER BY C.[County]
		, C.[City]
