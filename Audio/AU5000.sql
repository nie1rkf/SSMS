
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_AGENCY		VARCHAR(20)
DECLARE @PARM_SHOW_CUSTOMER	BIT

SET @PARM_CLIENTID = '102457'
SET @PARM_AGENCY = 'FRA'
SET @PARM_SHOW_CUSTOMER = 0


IF @PARM_SHOW_CUSTOMER = 1 -- Show Customer information
BEGIN
	SELECT	[Company No_]			AS Company_No
			, [Company Name]		AS Company_Name
			, No_					AS Customer_No
			, Name					AS Customer_Name
			, Address				AS Address
			, CASE WHEN City = '' THEN '' ELSE City END
				+ CASE WHEN County = '' THEN '' 
					WHEN City = '' AND County <> '' THEN County
					ELSE ', ' + County END
				+ CASE WHEN [Post Code] = '' THEN '' ELSE ' ' + [Post Code] END AS CSZ
			, CASE WHEN [regulatory_agency]	= '' THEN 'Not Assigned'
				ELSE [regulatory_agency] END AS Reg_Agency
	FROM [dbo].[Examinetics$Contact]
	WHERE  ([Company No_] = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
		AND No_ NOT IN ('100000','100001','100007','110057','111307','111380','110792')
		AND [Inactive] = 0
		AND [Type] IN (0, 2)
		AND [regulatory_agency] = @PARM_AGENCY
	ORDER BY [Company Name]
			, Name
END
ELSE
IF @PARM_SHOW_CUSTOMER = 0 -- Don't Show Customer information
BEGIN
	SELECT	DISTINCT CO.[Company No_]		AS Company_No
			, CO.[Company Name]		AS Company_Name
			, NULL					AS Customer_No
			, NULL					AS Customer_Name
			, CO.Address			AS Address
			, CASE WHEN CO.City = '' THEN '' ELSE CO.City END
				+ CASE WHEN CO.County = '' THEN '' 
					WHEN CO.City = '' AND CO.County <> '' THEN CO.County
					ELSE ', ' + CO.County END
				+ CASE WHEN CO.[Post Code] = '' THEN '' ELSE ' ' + CO.[Post Code] END AS CSZ
			, CASE WHEN CUST.[regulatory_agency]	= '' THEN 'Not Assigned'
				ELSE CUST.[regulatory_agency] END AS Reg_Agency
	FROM [dbo].[Examinetics$Contact] CUST
		INNER JOIN [dbo].[Examinetics$Contact] CO ON CO.No_ = CUST.[Company No_]
	WHERE  (CUST.[Company No_] = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
		AND CUST.[Company No_] NOT IN ('100000','100001','100007','110057','111307','111380','110792')
		AND CUST.[Inactive] = 0
		AND CUST.[Type] IN (0, 2)
		AND CUST.[regulatory_agency] = @PARM_AGENCY
	ORDER BY CO.[Company Name]
			
END

--SELECT *
--FROM [dbo].[Examinetics$Contact]
--WHERE [Company No_] = '100813'
--	AND [Inactive] = 0
--	AND [Type] IN (0, 2)
--	ORDER BY Name	
			
