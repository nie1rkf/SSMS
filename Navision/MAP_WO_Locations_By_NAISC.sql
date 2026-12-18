DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_NAISC	VARCHAR(5)

SET @PARM_START	= '12/29/2013'
SET	@PARM_STOP	= '3/29/2014'
SET @PARM_NAISC	= '31'

DECLARE @TBL_FINAL TABLE
(
	DESCRIPTION		VARCHAR(8000)
	, Code			VARCHAR(20)
	, ST			VARCHAR(30)
	, SpatialData	GEOGRAPHY
	, WO_No_CT		INT
)

INSERT INTO @TBL_FINAL	
	SELECT	Description
			, N1.Code
			, T.ST
			, T.SpatialData
			, COUNT(T.WO_No) AS WO_No_CT
	FROM
	(
		SELECT dbo.uf_NAV_AccountingPeriodNo(COALESCE(NULLIF(WOH.[Service End Date], CONVERT(DATETIME, '1/1/1753')), WOH.[Service Start Date])) AS Period
				, LEFT(C.NAISC_Code, 2) AS Short_NAISC_Code
				--, CASE WHEN C.NAISC_Code <> '' THEN N.Description ELSE 'Unknown' END AS Description
				, WOH.[Service State] AS ST
				, WOH.[Service Post Code] AS ZIP
				, WOH.No_ AS WO_No
				, CONVERT(DEC(38, 10), ZIP.LATITUDE) AS LATITUDE
				, CONVERT(DEC(38, 10), ZIP.LONGITUDE) AS LONGITUDE
				, 'POINT(' + ZIP.LONGITUDE + ' ' + ZIP.LATITUDE + ')' AS SpatialData
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
			LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$NAICS_Codes N ON N.Code = C.NAISC_Code
			LEFT OUTER JOIN EXAM_PROD.dbo.EXM_ZipCode ZIP ON ZIP.ZIP_CODE = LEFT(WOH.[Service Post Code], 5) COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE WOH.[Service Start Date] > @PARM_START AND WOH.[Service End Date] < @PARM_STOP
			AND WOH.Status NOT IN ('CANCELLED', 'LOST')
			AND (WOH.[Service State] <> '' AND WOH.[Service State] NOT IN ('HI', 'AK'))
			AND N.Code IS NOT NULL
			AND (ZIP.LATITUDE IS NOT NULL OR ZIP.LONGITUDE IS NOT NULL)
	) T
		INNER JOIN EXAM_PROD.dbo.Examinetics$NAICS_Codes N1 ON N1.Code = T.Short_NAISC_Code
	WHERE (('31' IN (@PARM_NAISC) AND N1.Code IN ('31', '32', '33'))
		OR ('44' IN (@PARM_NAISC) AND N1.Code IN ('44', '45'))
		OR ('48' IN (@PARM_NAISC) AND N1.Code IN ('48', '49')))
		OR (Short_NAISC_Code IN (@PARM_NAISC) AND N1.Code NOT IN ('31', '32', '33', '44', '45', '48', '49'))
	
	--WHERE Short_NAISC_Code IN (@PARM_NAISC)
	GROUP BY T.ST
			, N1.Code
			, Description
			, T.SpatialData

SELECT * FROM @TBL_FINAL ORDER BY ST, DESCRIPTION

--SELECT	MIN(Code) AS Code
--		, Description
--FROM EXAM_PROD.dbo.Examinetics$NAICS_Codes
--WHERE LEN(Code) = 2
--GROUP BY Description
--ORDER BY Description


