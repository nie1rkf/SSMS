declare @PARM_ContractNum varchar(20)
declare @PARM_ContractView int
declare @PARM_Customer_No	varchar(12)

set @PARM_ContractNum = '152124'
set @PARM_ContractView = 0
set @PARM_Customer_No = '111738'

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
						AND CTR.contract_type IN ('TC-C', 'TC-L')
						AND NULLIF(CON.[E-Mail], '') IS NOT NULL
			) X ON X.Contract_Parent_No = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
		WHERE CUS.INACTIVE = 0
			AND NULLIF(CON1.[E-Mail], '') IS NOT NULL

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
			AND NULLIF(CON1.[E-Mail], '') IS NOT NULL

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
			AND NULLIF(CON1.[E-Mail], '') IS NOT NULL
	) T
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
		SELECT	DISTINCT T.Contract_No
				, T.Customer_No
				, T.Customer_Name
				, T.Customer_Name + CASE WHEN T.Customer_No = '' THEN '' ELSE ' (' + T.Customer_No + ')' END AS ORG_Label
		FROM
		(
			SELECT	DISTINCT C.contract_no	AS Contract_No
					, CC.customer_no COLLATE Latin1_General_100_CI_AS		AS Customer_No
					, CON.Name		AS Customer_Name
			FROM EXM_NAVISION.dbo.Examinetics$Contract C
				INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC ON CC.contract_no = C.contract_no COLLATE Latin1_General_100_CI_AS
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CON ON CON.No_ = CC.customer_no COLLATE Latin1_General_100_CI_AS
									AND CON.Inactive = 0
			UNION
			SELECT	C.contract_no	AS Contract_No
					, CON.No_		AS Customer_No
					, CON.Name		AS Customer_Name
			FROM dbo.Examinetics$Contract C
				INNER JOIN dbo.Examinetics$Customer CON ON CON.company_no = C.customer_no
														AND CON.Inactive = 0
		) T
			INNER JOIN dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				ON WOH.[Customer No_] = T.Customer_No
		WHERE T.Contract_No = @PARM_ContractNum
			AND YEAR(WOH.[Service Start Date]) BETWEEN @PARM_START_YR AND @PARM_STOP_YR
			AND S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL', 'BOOKED', 'COMMUNICATED', 'SCHEDULED')
		ORDER BY ORG_Label

	IF NOT EXISTS (SELECT 1 FROM #TBL_TEMP)
	BEGIN
		SELECT	'999999'	AS Contract_No		
			   , '999999' AS Customer_No
			   , 'NA'	AS Customer_Name
			   , 'No WO''s Are Scheduled' AS Customer_Label
	END
	ELSE
	BEGIN
		SELECT	Contract_No	
				, Customer_No
				, Customer_Name
				, Customer_Label	
		FROM #TBL_TEMP
	END
END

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
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
						LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
			ON C.No_ = CUS.No_
			INNER JOIN #TBL_SALES S ON S.Salesperson = C.[Salesperson Code] COLLATE Latin1_General_100_CI_AS
		WHERE C.No_ = @PARM_Customer_No
			AND NULLIF(CON.[E-Mail], '') IS NOT NULL