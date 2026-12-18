declare @PARM_WO varchar(20)

set @PARM_WO = '685938'
--set @PARM_WO = '110198'
--set @PARM_WO = '506742'

SELECT  CASE WHEN C.No_ = CustInfo.No_ THEN 1 ELSE ROW_NUMBER() OVER (ORDER BY S.Service_Start_Date) + 1 END	AS ROWNO
		, WOH.No_											AS WO_No
		, COMP.No_											AS CoInfo_CompanyNo
		, COMP.CDT_ICode									AS CoInfo_CDT_ICode
		, Nav_Reports.dbo.NAV_ContactName(Nav_Reports.dbo.NAV_ReportingParent(COMP.No_, 3), 0)			AS CoInfo_CompanyName
		, NULLIF(C.[Facility No_], '')						AS ConInfo_DivNo
		, Nav_Reports.dbo.NAV_ContactName(C.No_, 1)			AS ConInfo_DivName
		, C.No_												AS ConInfo_ContactNo
		, C.Name											AS ConInfo_ContactName
		, C.City											AS ConInfo_City
		, C.County											AS ConInfo_State
		, C.set_code										AS ConInfo_SetCode
		--, CASE	WHEN COMP.Auto_VanSprint_Download = 2 
		--		THEN COMP.CDT_ICode + '_' 
		--			+ CONVERT(VARCHAR(4), YEAR(DATEADD(d, - DATEPART(dw, S.Service_Start_Date) + 1, S.Service_Start_Date))) + '_0'
		--			+ CASE	WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(DATEADD(d, - DATEPART(dw, S.Service_Start_Date) + 1, S.Service_Start_Date)) IN (1, 2, 3) THEN '1'
		--					WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(DATEADD(d, - DATEPART(dw, S.Service_Start_Date) + 1, S.Service_Start_Date)) IN (4, 5, 6) THEN '2'
		--					WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(DATEADD(d, - DATEPART(dw, S.Service_Start_Date) + 1, S.Service_Start_Date)) IN (7, 8, 9) THEN '3'
		--					WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(DATEADD(d, - DATEPART(dw, S.Service_Start_Date) + 1, S.Service_Start_Date)) IN (10, 11, 12) THEN '4' END
		, CO.CDT_ICode + '00' 
				+ RIGHT('0' + CONVERT(VARCHAR(2), MONTH(DATEADD(DAY, - DATEPART(WEEKDAY, S.Service_Start_Date) + 1, CONVERT(DATE, S.Service_Start_Date)))), 2)
				+ RIGHT('0' + CONVERT(VARCHAR(2), DAY(DATEADD(DAY, - DATEPART(WEEKDAY, S.Service_Start_Date) + 1, CONVERT(DATE, S.Service_Start_Date)))), 2) AS ConInfo_DatabaseLink
		, CASE WHEN DATEDIFF(DAY, GETDATE(), DATEADD(DAY, -DATEPART(WEEKDAY, S.Service_Start_Date) + 1, S.Service_Start_Date)) > 3 THEN 1 ELSE 0 END AS Hide_DatabaseLink
		, C.[Salesperson Code]								AS ConInfo_Sales
		, CustInfo.No_										AS Cust_No
		, CustInfo.Name										AS Cust_Name
		, CustInfo.Address									AS Cust_Address
		, CustInfo.[Address 2]								AS Cust_Address2
		, CustInfo.City										AS Cust_City
		, CustInfo.County									AS Cust_State
		, CustInfo.[Post Code]								AS Cust_Zip
		, CustInfo.[Phone No_]								AS Cust_Phone
		, CustInfo.set_code									AS Cust_setcode
		, CustInfo.CDT_ICode								AS Cust_ICode
		, C.regulatory_agency								AS Reg_Agency
		, C.spiro_ref										AS Spiro_Ref

		, WOH.[Account Administrator]						AS WOH_AA
		, WOH.Source										AS WOH_Source
		, WOH.[Primary Unit No_]							AS Prime_Unit
		, WOC.Customer_PO									AS Cust_PO
		, WOC.[Blank Cards Required]						AS Blank_Cards
		, WOC.[Spanish Cards Required]						AS Spanish_Cards
		, WOC.Questionnaires								AS Questionnaires
		, WOC.Confirm_Letter								AS Confirm_Letter
		, WOC.general_hq									AS general_hq
		, WOC.worker_hq										AS worker_hq
		, WOC.dot_book										AS dot_book
		, WOC.hear_hist										AS hear_hist
		, WOC.med_hist										AS med_hist
		, WOC.hear_quest									AS hear_quest
		, WOC.span_rc_quest									AS span_rc_quest
		, WOC.span_oc_quest									AS span_oc_quest
		, CASE WHEN WOC.Confirm_Sent IS NOT NULL AND YEAR(WOC.Confirm_Sent) <> 1753 THEN CONVERT(VARCHAR(10), WOC.Confirm_Sent, 1) END AS WO_Confirm
		, CASE WHEN WOC.Prep_Sent IS NOT NULL AND YEAR(WOC.Prep_Sent) <> 1753 THEN CONVERT(VARCHAR(10), WOC.Prep_Sent, 1) END AS WO_Prep
		, WOC.Prep_Note										AS Prep_Note
		, CASE WHEN CustInfo.CAL_sent IS NOT NULL AND YEAR(CustInfo.CAL_sent) <> 1753 THEN CONVERT(VARCHAR(10),CustInfo.CAL_sent, 1) END AS CAL_Sent
		, CASE WHEN CustInfo.CAL_agreed IS NOT NULL AND YEAR(CustInfo.CAL_agreed) <> 1753 THEN CONVERT(VARCHAR(10), CustInfo.CAL_agreed, 1) END AS CAL_Agreed
		, CustInfo.CAL_inherited							AS CAL_inherited
		, S.WO_Status										AS WO_Status
		, WOH.[Service Address]								AS Service_Address
		, WOH.[Service Address 2]							AS Service_Address2
		, WOH.[Service City]								AS Service_City
		, WOH.[Service State]								AS Service_State
		, WOH.[Service Post Code]							AS Service_Zip
		, WOH.service_type								AS Service_Type
		, WOH.[Time Zone]									AS Time_Zone
		, S.Service_Start_Date								AS Service_Start
		, S.Service_End_Date								AS Service_End
		, WOC.Communicate_To								AS Communicate_To
		, WOH.Req_Spanish									AS Req_Spanish
		, WOH.[New Customer]								AS New_Customer
		, CASE WHEN WOH.NUT_program = 1 THEN 'NUT' ELSE
				 COALESCE(STUFF((SELECT DISTINCT ', ' + No_
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
						WHERE Type = 2
							AND No_ <> ''
							AND [Work Order No_]  = WOH.No_
						FOR XML PATH('')),1,1,''), 'N/A') END AS Multiple_Units

FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
							--AND WOC.[Customer No_] = WOH.[Customer No_]
	INNER JOIN dbo.Examinetics$Customer CustInfo ON CustInfo.No_ = WOC.[Customer No_]
	INNER JOIN dbo.[Examinetics$Contact] CO ON CO.[No_] = MIS_Reports.dbo.uf_NAV_ContactHierarchy(WOC.[Customer No_],6)
	INNER JOIN dbo.[Examinetics$Contact] COMP ON COMP.[No_] = C.[Company No_]
	LEFT OUTER JOIN dbo.[Examinetics$Additional Contacts] RT_AD ON RT_AD.Contact_no = CustInfo.[Report-To Contact No_]
							AND RT_AD.Customer_no = WOC.[Customer No_]
							AND RT_AD.Type = 'REPORT-TO'
WHERE WOH.No_ = @PARM_WO