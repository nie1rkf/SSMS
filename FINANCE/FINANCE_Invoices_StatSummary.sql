
DECLARE @PARM_CLIENTID		VARCHAR(20)
DECLARE @PARM_FACILITYID	VARCHAR(20)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

SET @PARM_CLIENTID		= '100813'
SET @PARM_FACILITYID	= '236618'
SET @PARM_START	= '8/1/2020'
SET @PARM_STOP	= '8/31/2020'

DECLARE @PARM_ROW_HEIGHT	DEC(10,2)
SET @PARM_ROW_HEIGHT = 3.7

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Company_No				VARCHAR(20)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, Customer_Address		VARCHAR(50)
	, Customer_CSZ			VARCHAR(200)
	, BillToName			VARCHAR(50)
	, BillToAddress			VARCHAR(50)
	, BillToCSZ				VARCHAR(200)
	, Invoice_No			VARCHAR(30)
	, Invoice_Date			DATETIME
	, Due_Date				DATETIME
	, Payment_Terms_Code	VARCHAR(10)
	, PO_Number				VARCHAR(20)
	, Completed_No			INT
	, WO_No					VARCHAR(20)
	, WOL_Description		VARCHAR(200)
	, Unit_Price			DEC(10,2)
	, Total_Price			DEC(10,2)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Unit					VARCHAR(30)
)

INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]				AS Company_No
			, C.[Company Name]			AS Company_Name
			, C.No_						AS Customer_No
			, C.Name					AS Customer_Name
			, C.Address					AS Customer_Address
			, NULLIF(C.City + ', ' + C.County + ' ' + C.[Post Code], ',  ')	AS Customer_CSZ
			, BT.Name					AS BillToName
			, BT.Address				AS BillToAddress
			, NULLIF(BT.City + ', ' + BT.County + ' ' + BT.[Post Code], ',  ') AS BillToCSZ
			, SIH.No_					AS Invoice_No
			, SIH.[Posting Date]		AS Invoice_Date
			, CASE WHEN LEFT(CUS.[Payment Terms Code], 3) = 'NET' THEN DATEADD(d, CONVERT(INT, RIGHT(CUS.[Payment Terms Code], 2)), SIH.[Posting Date]) END AS Due_Date
			, CUS.[Payment Terms Code]	AS Payment_Terms_Code
			, NULL						AS PO_Number
			, CONVERT(INT, SIL.Quantity)		AS Completed_No
			, WOH.No_							AS WO_No
			, SIL.Description					AS WOL_Description
			, CONVERT(DEC(10,2), SIL.[Unit Price]) AS Unit_Price
			, CONVERT(DEC(10,2), SIL.Amount)	AS Total_Price
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[Service End Date]	AS Service_End_Date
			, COALESCE(RSE.Unit, WOH.service_type)	AS Unit
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = C.No_
		LEFT OUTER JOIN dbo.Examinetics$Contact BT on BT.No_ = CUS.[Billing Contact No_]
		INNER JOIN dbo.[Examinetics$Sales Invoice Header] SIH
		INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = SIH.No_
			ON SIH.[Work Order No_] = WOH.No_
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT [Work Order No_] AS WO_No
						, Description			AS Unit
				FROM dbo.[Examinetics$Resource Schedule Entry]
				WHERE Type = 2
			) RSE ON RSE.WO_No = WOH.No_
	WHERE C.[Company No_] = @PARM_CLIENTID
		AND C.No_ IN (@PARM_FACILITYID)
		AND SIH.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP

SELECT	T.*
		, @PARM_ROW_HEIGHT - (CT * .167) AS ROW_HEIGHT
FROM #TBL_TEMP T
	INNER JOIN
		(
			SELECT	Invoice_No
					, COUNT(*) CT
			FROM #TBL_TEMP
			GROUP BY Invoice_No
		) C ON C.Invoice_No = T.Invoice_No
ORDER BY Invoice_No
	, Total_Price