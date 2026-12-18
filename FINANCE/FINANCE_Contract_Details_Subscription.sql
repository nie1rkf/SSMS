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

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Contract_Parent			VARCHAR(20)
	, Contract_Parent_Name	VARCHAR(50)
	, Contract_No			VARCHAR(20)
	, Contract_View			INT
	, Include_LetterHead	BIT
	, SiteToEmail			VARCHAR(256)
	, Subject_Header		VARCHAR(256)
	, Comments				VARCHAR(8000)
)

INSERT INTO #TBL_SALES
	VALUES	('JOCONNOR', 'Jason O''Connor', 'National Sales Manager', '913.748.2078', '913.424.5333', 'joconnor@examinetics.com')
			, ('KCHICK', 'Kim Chick', 'Commercial Excellence and West Coast Manager', '913.323.2454', '469.438.3920', 'kim.chick@examinetics.com')
			, ('BBLACK', 'Jason Prichard', 'Regional Sales Manager', '913.323.2429', '', 'jason.prichard@examinetics.com')
			, ('JPRICHARD', 'Jason Prichard', 'Regional Sales Manager', '913.323.2429', '', 'jason.prichard@examinetics.com')
			, ('CDOERSTE', 'Clay Doerste', 'Regional Sales Manager', '913.748.2098', '913.205.4144', 'clay.doerste@examinetics.com')
			, ('SGAY', 'Stephen Gay', 'National Sales Manager', '913.748.2055', '267.210.4362', 'stephen.gay@examinetics.com')
			, ('BBLACK', 'Brian Black', 'National Sales Manager', '913.748.2070', '', 'brian.black@examinetics.com')

--INSERT INTO #TBL_TEMP
	SELECT	DISTINCT C.[Company No_] AS Company_No
			, C.[Company Name]		AS Company_Name
			, CTR.Contract_Contact	AS Contract_Parent
			, CUST.Name				AS Contract_Parent_Name
			, CTR.FirstContactNo
			, CTR.Contract_No		AS Contract_No
			, CTR1.contract_type	AS Contract_Type
			, 1						AS Contract_View
			, 'true'				AS Include_LetterHead
			, CON.[E-Mail]			AS SiteToEmail
			, 'Examinetics ' + CUST.Name + ' Standard Price List with a Terms and Conditions' AS Subject_Header
			, cust.contract_parent
			--, '<p style="font-family:Calibri,serif;font-size:16px;">'
			--	+ 'Dear ' + CASE WHEN CON.Name IS NOT NULL AND CHARINDEX(' ', CON.Name) - 1 > 1 THEN LEFT(CON.Name, CHARINDEX(' ', CON.Name) - 1) ELSE CON.Name END + ',<br><br>'
			--	+ 'Examinetics, Inc. looks forward to providing mobile and on-site screening and testing services to your company.<br>'
			--	+ 'We have attached your Price List which outlines the pricing for your typically requested services.<br>'
			--	+ 'Our Terms and Conditions of sale are also provided for your convenience.<br><br>'
			--	+ 'Please review this information and feel free to reach out to your sales manager if you have any questions (contact information included below).<br>'
			--	+ 'As always, we look forward to providing you and your employees with all your safety and compliance testing needs.<br>'
			--	+ 'Your Customer Service Coordinators (CSC) will be reaching out in the upcoming weeks to your facility/facilities (or your designated representative)<br>'
			--	+ 'to assist with all of your scheduling requirements.<br><br>'
			--	+ 'On behalf of Examinetics, thank you for giving us the opportunity to serve your organization.<br>'
			--	+ 'Again, if you have any questions regarding this letter, please contact me at ' + T.OfficePhone COLLATE Latin1_General_100_CI_AS + '.<br><br>'
			--	+ 'Sincerely,</p>'
			--	+ '<span style="font-family:Calibri,serif;font-size:18px;color:#222c7d";><b>' + T.DisplayName + '</b></span><br>'
			--	+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;">' + T.SalesTitle + '</span><br>'
			--	+ '<span style="font-family:Calibri,serif;font-size:24px;color:#222c7d;"><b>examinetics</b></span><br>'
			--	+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;">' + T.OfficePhone + ': office</span><br>'
			--	+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;">' + COALESCE(NULLIF(T.MobilePhone, ''), T.OfficePhone) + ': mobile</span><br>'
			--	+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="mailto:' + T.CompanyEmail + '">' + T.CompanyEmail + '</a></b></span><br>'
			--	+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="http://www.examinetics.com">www.examinetics.com</a></b></span>' AS Commnets
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date

		INNER JOIN DataPipe_PROD.dbo.vw_EXM_Contact_Contract_to_Use CTR 
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract CTR1 ON CTR1.contract_no = CTR.Contract_No
															AND CTR1.contract_type NOT IN ('CLIENT CONTRACT', 'CAL')
				INNER JOIN #TBL_SALES T ON T.Salesperson = CTR1.salesperson COLLATE Latin1_General_100_CI_AS
			ON CTR.FirstContactNo = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS

		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUST 
				LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
			ON CUST.No_ = WOH.[Customer No_] -- CTR.Contract_Contact --CTR.FirstContactNo
				AND CUST.Source IN ('', 'EXAMINETICS', 'ENVIROMED', 'OTG')
	WHERE D.AccountingPeriodYear = YEAR(GETDATE()) + 1
		AND D.AccountingPeriodNumber IN (1, 2, 3)
		-- OPEN WOs
		--AND S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL')
		-- BOOKED WOs
		AND S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED')
		--AND S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'CLOSED', 'LOST', 'CANCELLED')
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		AND CON.No_ IS NOT NULL
		--AND CTR.contract_no = '134761'

--SELECT DISTINCT Contract_Parent
--		, Contract_No
--		, Contract_View
--		, Include_LetterHead
--		--, SiteToEmail
--		, 'Contracts@examinetics.com' AS SiteToEmail
--		, Subject_Header
--		, Comments
--FROM #TBL_TEMP

