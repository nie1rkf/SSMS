DECLARE @PARM_ContractNum	VARCHAR(20)
SET @PARM_ContractNum	= '162408'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Company_No				VARCHAR(20)
	, Company_Name			VARCHAR(50)
	, Contract_Parent_No	VARCHAR(20)
	, Contract_Parent_Name	VARCHAR(50)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
)


INSERT INTO #TBL_TEMP
	SELECT	CUS.COMPANY AS Company_No
			, CUS.COMPANY_NAME AS Company_Name
			, X.Contract_Parent_No
			, X.Contract_Parent_Name
			, CUS.ORG_ID AS Customer_No
			, CUS.ORG_NAME AS Customer_Name
	FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL CUS
		INNER JOIN
			(
				SELECT	CTR.customer_no		AS Contract_Parent_No 
						, C.Name			AS Contract_Parent_Name
				FROM dbo.Examinetics$Contract CTR
					INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
				WHERE CTR.contract_no = @PARM_ContractNum
					AND (CTR.contract_type IN ('TC-C', 'TC-L', 'TC-M')
						OR CTR.contract_type = 'CLIENT CONTRACT')
			) X ON X.Contract_Parent_No = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
	WHERE CUS.INACTIVE = 0

INSERT INTO #TBL_TEMP
	SELECT	CUS.COMPANY AS Company_No
			, CUS.COMPANY_NAME AS Company_Name
			, X.Contract_Parent_No
			, X.Contract_Parent_Name
			, CUS.ORG_ID AS Customer_No
			, CUS.ORG_NAME AS Customer_Name
	FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL CUS
		INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
		INNER JOIN
			(
				SELECT	CTR.customer_no		AS Contract_Parent_No 
						, C.Name			AS Contract_Parent_Name
				FROM dbo.Examinetics$Contract CTR
					INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
				WHERE CTR.contract_no = @PARM_ContractNum
					AND CTR.contract_type IN ('TC-D-L', 'TC-C-L', 'TC-D')
			) X ON CHARINDEX(X.Contract_Parent_No COLLATE Latin1_General_100_CI_AS, CUS.HIERARCHY) > 0
	WHERE CUS.INACTIVE = 0
		AND CON.Source IN ('EXAMINETICS', '', 'OTG', 'ENVIROMED', 'IHI')
		AND CUS.ORG_ID NOT IN (SELECT Customer_No FROM #TBL_TEMP)

SELECT * 
	, Customer_Name + ' (' + Customer_No + ')' AS Customer_Label
FROM #TBL_TEMP ORDER BY Customer_Name
/*
--==========================================================================================================================================
-- FINANCE_Contract_Details Letterhead subreport
--==========================================================================================================================================
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_SALES'))
DROP TABLE #TBL_SALES;

CREATE TABLE #TBL_SALES
(
	Salesperson		VARCHAR(20)
	, DisplayName	VARCHAR(100)
	, SalesTitle	VARCHAR(256)
	, OfficePhone	VARCHAR(20)
	, MobilePhone	VARCHAR(20)
	, CompanyEmail	VARCHAR(256)
)

INSERT INTO #TBL_SALES
	VALUES	('JOCONNOR', 'Jason O''Connor', 'National Sales Manager', '913.748.2078', '913.424.5333', 'joconnor@examinetics.com')
			, ('JPRICHARD', 'Jason Prichard', 'Regional Sales Manager', '913.323.2429', '', 'jason.prichard@examinetics.com')
			, ('CDOERSTE', 'Clay Doerste', 'Regional Sales Manager', '913.748.2098', '913.205.4144', 'clay.doerste@examinetics.com')
			, ('SGAY', 'Stephen Gay', 'National Sales Manager', '913.748.2055', '267.210.4362', 'stephen.gay@examinetics.com')

		SELECT	DISTINCT C.[Company No_] AS Company_No
				, C.[Company Name]	AS Company_Name
				, C.No_				AS Customer_No
				, C.Name			AS Customer_Name
				, NULLIF(C.Address, '')	AS Customer_Address
				, NULLIF(C.City + ', ' + C.County + ' ' + C.[Post Code], ', ') AS Customer_CSZ
				, CON.Name			AS Contact_Name
				, CASE	WHEN CON.Name IS NOT NULL AND CHARINDEX(' ', CON.Name) - 1 > 1 THEN LEFT(CON.Name, CHARINDEX(' ', CON.Name) - 1) ELSE CON.Name END AS Contact_FirstName
				, CON.[E-Mail]	AS Contact_Email
				, 'Examinetics ' + C.Name + ' (' +  C.No_ + ') Standard Price List with a Terms and Conditions' AS Subject_Header
				, S.DisplayName	AS SalesPersonName
				, S.SalesTitle	AS SalesTitle
				, S.OfficePhone AS SalesOfficePhone
				, S.MobilePhone AS SalesMobilePhone
				, S.CompanyEmail AS CompanyEmail
		FROM EXM_NAVISION.dbo.Examinetics$Contact C
			LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
						LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
				ON C.No_ = CUS.No_
			LEFT OUTER JOIN #TBL_SALES S ON S.Salesperson = C.[Salesperson Code] COLLATE Latin1_General_100_CI_AS
		WHERE C.No_ = @PARM_Customer_No
*/
/*
--==========================================================================================================================================
-- FINANCE_Contract_Details Main Report
--==========================================================================================================================================
DECLARE @PARM_ContractView	INT
DECLARE @PARM_OnDemand		INT

SET @PARM_ContractView	= 2
SET @PARM_OnDemand		= 0

DECLARE @PARM_START_YR INT
DECLARE @PARM_STOP_YR INT

SET @PARM_START_YR = (SELECT YEAR(start_date) FROM dbo.Examinetics$Contract WHERE Contract_No = @PARM_ContractNum)
SET @PARM_STOP_YR = (SELECT YEAR(end_date) FROM dbo.Examinetics$Contract WHERE Contract_No = @PARM_ContractNum)

IF @PARM_ContractView = 0
BEGIN
	SELECT	DISTINCT Contract_No
			, Customer_No
			, Customer_Name
			, Customer_Label
	FROM
	(
		SELECT	DISTINCT X.Contract_No
				, CUS.ORG_ID AS Customer_No
				, CUS.ORG_NAME AS Customer_Name
				, CUS.ORG_NAME + CASE WHEN CUS.ORG_ID = '' THEN '' ELSE ' (' + CUS.ORG_ID + ')' END AS Customer_Label
		FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL CUS
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS1
						LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON1 ON CON1.No_ = CUS1.[Site Contact No_]
				ON CUS.ORG_ID = CUS1.No_ COLLATE Latin1_General_100_CI_AS
			INNER JOIN
				(
					SELECT	CTR.customer_no		AS Contract_Parent_No 
							, C.Name			AS Contract_Parent_Name
							, CTR.contract_no	AS Contract_No
					FROM dbo.Examinetics$Contract CTR
						INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
									LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
							ON C.No_ = CUS.No_
					WHERE CTR.contract_no = @PARM_ContractNum
						AND CTR.contract_type IN ('TC-C', 'TC-L', 'TC-M')
						--AND NULLIF(CON.[E-Mail], '') IS NOT NULL
			) X ON X.Contract_Parent_No = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
		WHERE CUS.INACTIVE = 0
			--AND NULLIF(CON1.[E-Mail], '') IS NOT NULL

		UNION ALL
		SELECT	DISTINCT X.Contract_No
				, CUS.ORG_ID AS Customer_No
				, CUS.ORG_NAME AS Customer_Name
				, CUS.ORG_NAME + CASE WHEN CUS.ORG_ID = '' THEN '' ELSE ' (' + CUS.ORG_ID + ')' END AS Customer_Label
		FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL CUS
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS1
						LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON1 ON CON1.No_ = CUS1.[Site Contact No_]
				ON CUS.ORG_ID = CUS1.No_ COLLATE Latin1_General_100_CI_AS
			INNER JOIN
				(
					SELECT	CTR.customer_no		AS Contract_Parent_No 
							, C.Name			AS Contract_Parent_Name
							, CTR.contract_no	AS Contract_No
					FROM dbo.Examinetics$Contract CTR
						INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
									LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
							ON C.No_ = CUS.No_
					WHERE CTR.contract_no = @PARM_ContractNum
						AND CTR.contract_type IN ('CLIENT CONTRACT')
						--AND NULLIF(CON.[E-Mail], '') IS NOT NULL
			) X ON X.Contract_Parent_No = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
		WHERE CUS.INACTIVE = 0
			--AND NULLIF(CON1.[E-Mail], '') IS NOT NULL

		UNION ALL
		SELECT	DISTINCT X.Contract_No
				, CUS.ORG_ID AS Customer_No
				, CUS.ORG_NAME AS Customer_Name
				, CUS.ORG_NAME + CASE WHEN CUS.ORG_ID = '' THEN '' ELSE ' (' + CUS.ORG_ID + ')' END AS Customer_Label
		FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL CUS
			INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS1
						LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON1 ON CON1.No_ = CUS1.[Site Contact No_]
				ON CON.No_ = CUS1.No_
			INNER JOIN
				(
					SELECT	CTR.customer_no		AS Contract_Parent_No 
							, C.Name			AS Contract_Parent_Name
							, CTR.contract_no	AS Contract_No
					FROM dbo.Examinetics$Contract CTR
						INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
									LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
							ON C.No_ = CUS.No_
					WHERE CTR.contract_no = @PARM_ContractNum
						AND CTR.contract_type = 'TC-D'
						AND NULLIF(CON.[E-Mail], '') IS NOT NULL
				) X ON CHARINDEX(X.Contract_Parent_No COLLATE Latin1_General_100_CI_AS, CUS.HIERARCHY) > 0
		WHERE CUS.INACTIVE = 0
			AND CON.Source IN ('EXAMINETICS', '', 'OTG', 'ENVIROMED', 'IHI')
			--AND NULLIF(CON1.[E-Mail], '') IS NOT NULL

		UNION ALL
		SELECT	DISTINCT X.Contract_No
				, CUS.ORG_ID AS Customer_No
				, CUS.ORG_NAME AS Customer_Name
				, CUS.ORG_NAME + CASE WHEN CUS.ORG_ID = '' THEN '' ELSE ' (' + CUS.ORG_ID + ')' END AS Customer_Label
		FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL CUS
			INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS1
						LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON1 ON CON1.No_ = CUS1.[Site Contact No_]
				ON CON.No_ = CUS1.No_
			INNER JOIN
				(
					SELECT	CTR.customer_no		AS Contract_Parent_No 
							, C.Name			AS Contract_Parent_Name
							, CTR.contract_no	AS Contract_No
					FROM dbo.Examinetics$Contract CTR
						INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
					WHERE CTR.contract_no = @PARM_ContractNum
						AND CTR.contract_type IN ('TC-D-L', 'TC-C-L')
				) X ON CHARINDEX(X.Contract_Parent_No COLLATE Latin1_General_100_CI_AS, CUS.HIERARCHY) > 0
		WHERE CUS.INACTIVE = 0
			AND CON.Source IN ('EXAMINETICS', '', 'OTG', 'ENVIROMED', 'IHI')
			--AND NULLIF(CON1.[E-Mail], '') IS NOT NULL
	) T
	ORDER BY Customer_Label
END
ELSE
IF @PARM_ContractView IN (1,2)
BEGIN
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_TEMP'))
	DROP TABLE #TBL_TEMP;

	CREATE TABLE #TBL_TEMP
	(
		Contract_No			VARCHAR(20)
		, Customer_No		VARCHAR(20)
		, Customer_Name		VARCHAR(50)
		, Customer_Label	VARCHAR(100)
	)
	
	INSERT INTO #TBL_TEMP
		SELECT	DISTINCT WOH.contract_no AS Contract_No
				, WOH.[Customer No_]	AS Customer_No
				, WOH.[Customer Name]	AS Customer_Name
				, WOH.[Customer Name] + CASE WHEN WOH.[Customer No_] = '' THEN '' ELSE ' (' + WOH.[Customer No_] + ')' END AS ORG_Label
		FROM dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE WOH.contract_no = @PARM_ContractNum
			AND YEAR(WOH.[Service Start Date]) BETWEEN @PARM_START_YR AND @PARM_STOP_YR
			AND S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL', 'BOOKED', 'COMMUNICATED', 'SCHEDULED', 'SERVICED')
			AND ((WOH.service_type IN ('AUDIO', 'AUDIO NT', 'MMP', 'XRAY', 'ON DEMAND') AND @PARM_OnDemand = 1)
					OR (WOH.service_type IN ('AUDIO', 'AUDIO NT', 'MMP', 'XRAY') AND @PARM_OnDemand = 0))
		ORDER BY ORG_Label

	IF NOT EXISTS (SELECT 1 FROM #TBL_TEMP)
	BEGIN
		SELECT	C.contract_no	AS Contract_No
				, C.customer_no	AS Customer_No
				, CON.Name		AS Customer_Name
			   , 'No WO''s Are Scheduled' AS Customer_Label
		FROM dbo.Examinetics$Contract C
			INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = C.customer_no
							AND CON.Inactive = 0
		WHERE C.contract_no = @PARM_ContractNum
	END
	ELSE
	BEGIN
		SELECT	Contract_No	
				, Customer_No
				, Customer_Name
				, Customer_Label	
		FROM #TBL_TEMP
		ORDER BY Customer_Name
	END
END
*/
/*
DECLARE @PARM_CustomerNo VARCHAR(20)
DECLARE @PARM_EVENTID	VARCHAR(20)

SET @PARM_CustomerNo = '302964'
SET @PARM_EVENTID = '678329'
--=================================================================================================================================================
-- SubRpt_FINANCE_Contract_Performa in FINANCE_Contract_Detail report
--=================================================================================================================================================
DECLARE @PARM_START_YR INT
DECLARE @PARM_STOP_YR INT

SET @PARM_START_YR = (SELECT YEAR(start_date) FROM dbo.Examinetics$Contract WHERE Contract_No = @PARM_ContractNum)
SET @PARM_STOP_YR = (SELECT YEAR(end_date) FROM dbo.Examinetics$Contract WHERE Contract_No = @PARM_ContractNum)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
		Customer_No				VARCHAR(30)
		, Customer_Name			VARCHAR(50)
		, CSC					VARCHAR(65)
		, CSC_Name				VARCHAR(65)
		, CSC_EMail				VARCHAR(256)
		, CSC_Phone_No			VARCHAR(50)
		, WO_No					VARCHAR(20)
		, WO_Status				VARCHAR(20)
		, Contract_Year			VARCHAR(20)
		, Service_Start_Date	VARCHAR(10)
		, WOL_Description		VARCHAR(200)
		, WOL_FlowRate			VARCHAR(20)
		, WOL_Scheduled			INT
		, WOL_Price				DEC(10,2)
		, WOL_SubTotalAmount	DEC(10,2)
		, WOL_TaxAmount			DEC(10,2)
		, WOL_TotalAmount		DEC(10,2)
)

INSERT INTO #TBL_TEMP
	SELECT	WOH.[Customer No_]		AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.[Account Administrator]	AS CSC
			, COALESCE(E.[First Name] + ' ' + E.[Last Name], AD.displayname COLLATE Latin1_General_100_CI_AS) AS CSC_Name
			, COALESCE(E.[Company E-Mail], AD.mail COLLATE Latin1_General_100_CI_AS)	AS CSC_EMail
			, COALESCE(E.[Phone No_], AD.telephoneNumber COLLATE Latin1_General_100_CI_AS)	AS CSC_Phone_No
			, WOH.No_				AS WO_No
			, S.WO_Status			AS WO_Status
			, YEAR(CTR.end_date)	AS Contract_Year
			, CONVERT(VARCHAR(10), S.Service_Start_Date, 101)	AS Service_Start_Date
			, LTRIM(RTRIM(WOL.Description))	AS WOL_Description
			, WOL.flowrate			AS WOL_FlowRate
			, CONVERT(INT, WOL.[No_ Scheduled])	AS WOL_Scheduled
			, CONVERT(DEC(10,2), WOL.Price)		AS WOL_Price
			, CONVERT(DEC(10,2), WOL.[Amount])	AS WOL_SubTotalAmount
			, CONVERT(DEC(10,2), WOL.[Billable VAT Amount])	AS WOL_TaxAmount
			, CONVERT(DEC(10,2), WOL.[Amount] +  WOL.[Billable VAT Amount]) AS WOL_TotalAmount
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
												AND WOL.[Billing Option] = 'BILLABLE'
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN dbo.Examinetics$Contract CTR ON CTR.contract_no = WOH.contract_no
		INNER JOIN dbo.[Examinetics$User Setup] US 
			LEFT OUTER JOIN NET_INFO.dbo.EXM_AD_UserObject_Distinct AD ON AD.sAMAccountName = US.[User ID] COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.Examinetics$Employee E ON E.No_ = US.employee_no
		ON US.[User ID] = WOH.[Account Administrator]
	WHERE WOH.contract_no = @PARM_ContractNum
		AND WOH.[Customer No_] IN (@PARM_CustomerNo)
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
		AND (YEAR(WOH.[Service Start Date]) BETWEEN @PARM_START_YR AND @PARM_STOP_YR
			OR YEAR(WOH.[Service End Date]) BETWEEN @PARM_START_YR AND @PARM_STOP_YR)
		AND WOH.No_ IN (@PARM_EVENTID)

SELECT	T.*
	, CONVERT(VARCHAR(10), 10.5 - (4.75 + (T1.CT * .30) + ((T1.WO_CT - 1) * .775))) + 'in' AS ROW_HEIGHT
FROM #TBL_TEMP T
	INNER JOIN
		(
			SELECT	Customer_No
					, COUNT(DISTINCT WO_No) AS WO_CT
					, COUNT(*) CT
			FROM #TBL_TEMP
			GROUP BY Customer_No
		) T1 ON T1.Customer_No = T.Customer_No
*/

DECLARE @PARM_ContractView	INT
DECLARE @PARM_FacilityID	VARCHAR(20)
DECLARE @PARM_OnDemand		INT

SET @PARM_ContractView = 0
SET @PARM_FacilityID = '302964'
SET @PARM_OnDemand = 0

IF @PARM_ContractView <> 0
BEGIN
	DECLARE @PARM_START_YR INT
	DECLARE @PARM_STOP_YR INT

	SET @PARM_START_YR = (SELECT YEAR(start_date) FROM dbo.Examinetics$Contract WHERE Contract_No = @PARM_ContractNum)
	SET @PARM_STOP_YR = (SELECT YEAR(end_date) FROM dbo.Examinetics$Contract WHERE Contract_No = @PARM_ContractNum)

	SELECT	WOH.No_	 AS WO_No
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contract CTR ON CTR.contract_no = WOH.contract_no
	WHERE WOH.contract_no = @PARM_ContractNum
		AND WOH.[Customer No_] IN (@PARM_FacilityID)
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
		AND ((WOH.service_type IN ('AUDIO', 'AUDIO NT', 'MMP', 'XRAY', 'ON DEMAND') AND @PARM_OnDemand = 1)
				OR (WOH.service_type IN ('AUDIO', 'AUDIO NT', 'MMP', 'XRAY') AND @PARM_OnDemand = 0))
		AND (YEAR(WOH.[Service Start Date]) BETWEEN @PARM_START_YR AND @PARM_STOP_YR
			OR YEAR(WOH.[Service End Date]) BETWEEN @PARM_START_YR AND @PARM_STOP_YR)
END
ELSE
IF @PARM_ContractView = 0
BEGIN
	SELECT 'Not Applicable' AS WO_No
END

