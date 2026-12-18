IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No			VARCHAR(20)
	, Service_Type	VARCHAR(20)
	, Price			DEC(10,2)
)

INSERT INTO #TBL_TEMP
	SELECT DISTINCT C.[Company No_]
			, C.[Company Name]
			, WOH.[Customer No_]
			, WOH.[Customer Name]
			, WOH.service_type
			, WOL.[Work Order No_]
			, CTR.Contract_No
			--, wol.Description
			, P.price
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND WOL.Type = 'CHARGE'
													----and wol.Price = 275
													--and CHARINDEX('port', wol.description) > 0
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN MIS_Reports.DBO.Tableau_DimContracts CTR 
			LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS
												AND P.type = 'CHARGE'
												AND P.product_no = 'SAFETY SANI FUEL'
				ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS

	WHERE YEAR(S.Service_Date) = 2021
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
		AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'COVID', 'MMP', 'XRAY')
		AND WOH.Invoiced <> 1
		AND WOL.[Work Order No_] NOT IN (	SELECT WOL.[Work Order No_]
											FROM dbo.[Examinetics$Work Order Header] WOH
												INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																							AND WOL.Type = 'CHARGE'
												INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
											WHERE YEAR(S.Service_Date) = 2021
												AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
												AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'COVID', 'MMP', 'XRAY')
												AND WOL.No_ = 'SAFETY SANI FUEL')

	AND P.contract_no IS NULL

DECLARE @VAR_WO				VARCHAR(20)
DECLARE @VAR_ServiceType	VARCHAR(20)
DECLARE @VAR_Price			DEC(10,2)

DECLARE Cursor_WO cursor FOR
	SELECT WO_No, Service_Type, Price
	FROM #TBL_TEMP

	OPEN Cursor_WO
	FETCH NEXT
	FROM Cursor_WO
	INTO @VAR_WO, @VAR_ServiceType, @VAR_Price

	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		--========================================================================================================================================
		-- Create new WO
		--========================================================================================================================================
	DECLARE @New_Line_No	INT
	DECLARE @Customer_No	VARCHAR(20)
	DECLARE @Pricing_Amt	INT

	SET @New_Line_No = (SELECT COALESCE(MAX([Line No_]), 0) FROM EXM_NAVISION.[dbo].[Examinetics$Work Order Line] WHERE [Work Order No_] = @VAR_WO) + 10000
	SET @Customer_No = (SELECT [Customer No_] FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header]  WHERE No_ = @VAR_WO)
	--SET @Pricing_Amt = (SELECT	COALESCE(P.price, 0)
	--					FROM MIS_Reports.dbo.Tableau_DimContracts D 														
	--						INNER JOIN dbo.Examinetics$Contract CTR 												
	--								LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = CTR.contract_no										
	--																		AND P.product_no = 'SAFETY SANI FUEL'
	--							ON CTR.contract_no = D.Contract_No COLLATE Latin1_General_100_CI_AS											
	--					WHERE D.Customer_No = @Customer_No)

	INSERT INTO EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
				([Work Order No_], [Line No_], [Type], [No_], [Shift Code], [Quantity], [Unit of Measure], [Price], [Amount], [Service Order No_], [Service Order Line], [Customer No_]
				, [Customer Name], [No_ Sold], [No_ Scheduled], [No_ Serviced], [Description], [Billing Option], [No_ Completed], [Shift Date], [Date Completed], [Invoice No_]
				, [No_ Invoiced], [flowrate], [department_code], [gl_account_no], [division_code], [invoice_description], [check_price], [invoice_ready], [no_received], [received_date], [dcp_override])
		SELECT	@VAR_WO							AS [Work Order No_]
				, @New_Line_No					AS [Line No_]
				, 'CHARGE'						AS [Type]
				, 'SAFETY SANI FUEL'			AS [No_]
				, '' 							AS [Shift Code]
				, 0  							AS [Quantity]	
				, '' 							AS [Unit of Measure]
				, @VAR_Price					AS [Price]
				, @VAR_Price					AS [Amount]
				, ''							AS [Service Order No_]
				, 0								AS [Service Order Line]
				, @Customer_No					AS [Customer No_]
				, CONVERT(VARCHAR(30), CON.Name) AS [Customer Name]
				, 0								AS [No_ Sold]
				, 1								AS [No_ Scheduled]
				, 0								AS [No_ Serviced]
				, 'Safety Sanitation and Fuel'	AS [Description]
				, 'BILLABLE'					AS [Billing Option]
				, 0								AS [No_ Completed]
				, '1753-01-01 00:00:00.000'		AS [Shift Date]
				, '1753-01-01 00:00:00.000'		AS [Date Completed]
				, ''							AS [Invoice No_]
				, 0								AS [No_ Invoiced]
				, ''							AS [flowrate]
				, CASE WHEN @VAR_ServiceType IN ('AUDIO', 'COTTON DUST') THEN '540' ELSE '550' END AS [department_code]
				, '4101'						AS [gl_account_no]
				, '50'							AS [division_code]
				, 0								AS [invoice_description]
				, ''							AS [check_price]
				, 0								AS [invoice_ready]
				, 0								AS [no_received]
				, '1753-01-01 00:00:00.000'		AS [received_date]
				, 0								AS [dcp_override]
		FROM EXM_NAVISION.dbo.Examinetics$Contact CON
		WHERE CON.no_ = @Customer_No

		-- fetch next record
		FETCH NEXT
		FROM Cursor_WO
		INTO @VAR_WO, @VAR_ServiceType, @VAR_Price
	END
-- Release cursor
CLOSE Cursor_WO
DEALLOCATE Cursor_WO


	--AND WOL.No_ NOT IN ('', 'CANCEL', 'CHARGE', 'COVID TECH', 'COVID TECH 12', 'COVID TECH WKND', 'COVID TECH WKND 12'
	--					, 'DAY- 4M / 1 OHS', 'DAY- 4M / 3 OHS', 'DAY- 6M / 1 OHS', 'DAY- 8M / 1 OHS', 'DAY- 4M / 2 OHS'
	--					, 'DAY- MMP / 4 OHS', 'DAY- MMP / 1 OHS', 'DAY- MMP / 5 OHS', 'DAY- MMP / 3 OHS', 'DAY- MMP / 6 OHS', 'DAY- NUT'
	--					, 'DAY-4M AWAY', 'DAY-4M HOME', 'DAY-8M AWAY', 'DISCOUNT', 'EQUIPMENT', 'EXTRA TECH'
	--					, 'HDAY- 4M / 1 OHS', 'HDAY- 8M / 1 OHS', 'HDAY- MMP / 5 OHS', 'MAILING FEE', 'MINIMUM', 'MLP', 'NOTE'
	--					, 'NURSE FEE', 'OCCUSCAN', 'OT - MMP UNIT', 'OT - PHYSICIAN FEE', 'OT - PLHCP', 'OT RATE', 'OTHER'
	--					, 'PHLEBOTOMIST', 'PHYSICIAN FEE', 'PLHCP', 'PORTACOUNT', 'RESPIRATOR LOAN FEE'
	--					, 'SAFETY SANI FUEL', 'SANITATION FEE', 'SCANNING', 'SHIPPING & HANDLING', 'SHIPPING EXPEDITED'
	--					, 'TECH FEE', 'TECH FEE AWAY', 'WEEKEND UPCHARGE', 'XRAY MOBILE')

/*
SELECT WOL.*
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
												AND WOL.Type = 'CHARGE'
												AND WOL.[No_] = 'SAFETY SANI FUEL'
												AND WOL.[Description] = 'Safety Sanitation and Fuel'
--												AND WOL.Price <> 100
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
WHERE YEAR(S.Service_Date) = 2021
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
	AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'COVID', 'MMP', 'XRAY')



UPDATE dbo.[Examinetics$Work Order Line]
SET Price = 50
WHERE [Type] = 'CHARGE'
	AND [No_] = 'SAFETY SANI FUEL'
	AND [Description] = 'Safety Sanitation and Fuel'
	
*/