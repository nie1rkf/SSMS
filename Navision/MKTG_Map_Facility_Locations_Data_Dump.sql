declare @PARM_States	varchar(25)
declare @PARM_SourceType int
set @PARM_States = 'KS'
--set @PARM_SourceType = 1 -- 0 = Client Testing, 1 = Mobile Testing

SELECT	DISTINCT Customer_No
		, Customer_Name
		, Customer_Address
		, Customer_City
		, Customer_State
		, ZipCode
		, Longitude
		, Latitude
FROM
(
	SELECT	 WOH.No_					AS WO_No
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, C.Address				AS Customer_Address
			, C.City				AS Customer_City
			, C.County				AS Customer_State
			, C.[Post Code]			AS ZipCode
			, CONVERT(DEC(20,5), ZIP.LONGITUDE)	AS Longitude
			, CONVERT(DEC(20,5), ZIP.LATITUDE)	AS Latitude
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN 
			(
				SELECT	DISTINCT ZIP_CODE
						, LONGITUDE
						, LATITUDE
				FROM dbo.EXM_ZipCode 
			) ZIP ON ZIP.ZIP_CODE = LEFT(C.[Post Code], 5) COLLATE SQL_Latin1_General_CP1_CI_AS	
	--WHERE S.Service_Date >= DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) - 1, 0)
	WHERE S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND C.Inactive = 0
		AND C.Type IN (0, 2)
		--AND C.[Post Code] <> ''
		--AND (ZIP.LATITUDE IS NOT NULL OR ZIP.LONGITUDE IS NOT NULL)
		AND C.[Company No_] NOT In('100000','100001','100007','110057','111307','111380','110792')
		AND C.County IN (@PARM_States)
) T
	INNER JOIN
		(
			SELECT	Company_No
					, WO_No
					, BATCH_ID
					, Source_Type
			FROM DataPipe_PROD.dbo.BATCH
			WHERE ((Source_Type <> 'UNIT' AND @PARM_SourceType = 0) --0 = Client Testing, 1 = Mobile Testing
				OR (Source_Type = 'UNIT' AND @PARM_SourceType = 1)
				OR @PARM_SourceType IS NULL)
		) B ON B.WO_No = T.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
ORDER BY Customer_State
		, Customer_Name