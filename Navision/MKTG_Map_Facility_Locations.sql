DECLARE @PARM_States		VARCHAR(25)
DECLARE @PARM_SourceType	INT

SET @PARM_States = 'ALL'

DECLARE @TBL_STATES TABLE
(
	ST	VARCHAR(2)
)

INSERT INTO @TBL_STATES
	SELECT DISTINCT STATE AS ST
	FROM dbo.EXM_ZipCode
	WHERE STATE IN (@PARM_States) OR 'ALL' IN (@PARM_States)
		AND STATE <> ''
		AND STATE NOT IN ('AA', 'PR', 'AE', 'AP', 'AS', 'FM', 'GU', 'MH', 'MP', 'PW')

-- SELECT * FROM @TBL_STATES ORDER BY ST

DECLARE @TBL_FINAL TABLE
(
	Customer_No			VARCHAR(20)
	, Customer_Name		VARCHAR(30)
	, Customer_City		VARCHAR(30)
	, Customer_State	VARCHAR(30)
	, ZipCode			VARCHAR(20)
	, SpatialData		GEOGRAPHY
)
	
	INSERT INTO @TBL_FINAL
		SELECT	DISTINCT Customer_No
				, Customer_Name
				, Customer_City
				, Customer_State
				, ZipCode
				, 'POINT(' + LONGITUDE + ' ' + LATITUDE + ')' AS SpatialData
		FROM
		(
			SELECT	 WOH.No_					AS WO_No
					, WOH.[Customer No_]	AS Customer_No
					, WOH.[Customer Name]	AS Customer_Name
					, c.City				AS Customer_City
					, C.County				AS Customer_State
					, C.[Post Code]			AS ZipCode
					, ZIP.LONGITUDE
					, ZIP.LATITUDE
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				LEFT OUTER JOIN 
					(
						SELECT	DISTINCT ZIP_CODE
								, LONGITUDE
								, LATITUDE
						FROM dbo.EXM_ZipCode
						WHERE (LATITUDE <> '' OR LONGITUDE <> '' )
					) ZIP ON ZIP.ZIP_CODE = LEFT(C.[Post Code], 5) COLLATE SQL_Latin1_General_CP1_CI_AS	
			--WHERE S.Service_Date >= DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) - 1, 0)
			WHERE S.WO_Status NOT IN ('LOST', 'CANCELLED')
				AND C.Inactive = 0
				AND C.Type IN (0, 2)
				AND C.[Post Code] <> ''
				AND (ZIP.LATITUDE IS NOT NULL OR ZIP.LONGITUDE IS NOT NULL)
				AND C.[Company No_] NOT In('100000','100001','100007','110057','111307','111380','110792')
		) T
			INNER JOIN @TBL_STATES S ON S.ST = T.Customer_State
			INNER JOIN
				(
					SELECT	Company_No
							, WO_No
							, BATCH_ID
					FROM DataPipe_PROD.dbo.BATCH
					WHERE ((Source_Type <> 'UNIT' AND @PARM_SourceType = 0) --0 = Client Testing, 1 = Mobile Testing
						OR (Source_Type = 'UNIT' AND @PARM_SourceType = 1)
						OR @PARM_SourceType IS NULL)
				) B ON B.WO_No = T.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS

	SELECT	Customer_No		
			, Customer_Name	
			, Customer_City	
			, Customer_State
			, ZipCode		
			, SpatialData	
			, (SELECT ImageData FROM DataPipe_PROD.dbo.EXM_IMAGE WHERE ID = 16) AS Map_Circle
	FROM @TBL_FINAL t
	WHERE SpatialData IS NOT NULL
