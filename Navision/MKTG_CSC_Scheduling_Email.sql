DECLARE @PARM_CSC			VARCHAR(65)
DECLARE @PARM_WO_Status		VARCHAR(20)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_SERVICES		VARCHAR(20)
DECLARE @PARM_NEW_CUSTOMER	VARCHAR(20)
DECLARE @PARM_SOURCE		VARCHAR(20)
DECLARE @PARM_WARN			VARCHAR(20)
DECLARE @PARM_CREDITHOLD	INT

SET @PARM_CSC			= 'ALYSIA.MOORE'
SET @PARM_WO_Status		= 'OPEN'
SET @PARM_START			= '2025-11-16 00:00:00.000'
SET @PARM_STOP			= '2026-12-26 00:00:00.000'
SET @PARM_SERVICES		= 'AUDIO'
SET @PARM_NEW_CUSTOMER	= 'ALL'
SET @PARM_SOURCE		= /*'EXAMINETICS', '3RD_PARTY'*/ 'EXAMINETICS'
SET @PARM_WARN			= ''	
--SET @PARM_CREDITHOLD	= 1		/* NULL = All, 1 = Include Only Credit Holds, 0 = Do Not Include Credit Holds */

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	CSC_LNF_Name				VARCHAR(65)
	, Region_Name				VARCHAR(30)
	, Region_Type				VARCHAR(30)
	, Period_Name				VARCHAR(31)
	, Period_No					INT
	, Pd_Wk						VARCHAR(20)
	, Customer_No				VARCHAR(20)
	, Customer_Name				VARCHAR(50)
	, Customer_Address			VARCHAR(250)
	, Customer_City				VARCHAR(30)
	, Customer_State			VARCHAR(30)
	, Customer_ZipCode			VARCHAR(20)
	, WO_No						VARCHAR(20)
	, WO_Status					VARCHAR(20)
	, Lost_Reason			VARCHAR(50)
	, ON_DEMAND_Integrated		VARCHAR(20)
	, Date_Booked			DATETIME
	, Plan_Approved				VARCHAR(65)
	, Ship_Date					DATETIME
	, Service_Start_Date		DATETIME
	, Service_End_Date			DATETIME
	, Service_Type				VARCHAR(20)
	, WOL_OHS_Days				DEC(10,1)
	, RPR_Revenue				DEC(10,2)
	, Audio_Test_Category		VARCHAR(8000)
	, SS_Test_Category			VARCHAR(8000)
	, Multi_Tech				VARCHAR(5)
	, NUT						VARCHAR(5)
	, Unit						VARCHAR(8000)
	, Tech						VARCHAR(8000)
	, Prev_WO_No				VARCHAR(20)
	, Prev_WO_Status			VARCHAR(20)
	, Prev_Period_Name			VARCHAR(31)
	, Prev_Period_No			INT
	, Prev_Service_Start_Date	DATETIME
	, PREV_OHS_Days				DEC(10,1)
	, Audio_PREV_Test_Category	VARCHAR(8000)
	, SS_PREV_Test_Category		VARCHAR(8000)
	, PREV_Screening_Times		VARCHAR(800)
	, SaluxPostponedComments	VARCHAR(8000)
	, Site_Contact_No			VARCHAR(20)
	, SiteCoord_Name			VARCHAR(50)
	, SiteCoord_Address			VARCHAR(50)
	, SiteCoord_CSZ				VARCHAR(100)
	, SiteCoord_Phone			VARCHAR(30)
	, SiteCoord_Email			VARCHAR(80)
	, Program_Contact_No		VARCHAR(20)
	, [4-Days]					INT
	, [6-Days]					INT
	, [8-Days]					INT
	, MIN_Testing_Days			INT
	--, [Salux_4-Days_Highlight]	VARCHAR(20)
	, [Salux_6-Days_Highlight]	VARCHAR(20)
	, [Salux_8-Days_Highlight]	VARCHAR(20)
	, [4-Cost]					INT
	, [6-Cost]					INT
	, [8-Cost]					INT
	, MIN_Cost					INT
	, [Salux_4-Cost_Highlight]	VARCHAR(20)
	, [Salux_6-Cost_Highlight]	VARCHAR(20)
	, [Salux_8-Cost_Highlight]	VARCHAR(20)
	, Warning_Chkd_Date			DATETIME
	, Warning_Chkd_By			VARCHAR(65)
	, Warning_Flag				INT
	, Warning_Reason			VARCHAR(20)
	, Risk_Level				VARCHAR(20)
	, Risk_Level_Color			VARCHAR(20)
	, Company_No				VARCHAR(20)
	, Company_Name				VARCHAR(50)
	, Regulatory_Agency			VARCHAR(20)
	, WO_Source					VARCHAR(20)
	, Creation_Date				DATETIME
	, Contract_No				VARCHAR(20)
	, Expired_Date				DATETIME
	, WO_Error					VARCHAR(800)
	, Credit_Hold				DEC(10,2)
	, SSER_Comment				VARCHAR(800)
)

INSERT INTO #TBL_FINAL
	SELECT	-- General Info
			X.CSC_LNF_Name
			, X.Region_Name
			, X.Region_Type
			, X.Period_Name
			, X.Period_No
			, X.Pd_Wk

			-- Facility Info
			, X.Customer_No
			, X.Customer_Name
			, X.Customer_Address
			, X.Customer_City
			, X.Customer_State
			, X.Customer_ZipCode

			-- Work Order Info
			, X.WO_No
			, X.WO_Status
			, X.Lost_Reason
			, X.ON_DEMAND_Integrated
			, X.Date_Booked
			, X.Plan_Approved
			, X.Ship_Date
			, X.Service_Start_Date
			, X.Service_End_Date
			, X.Service_Type
			, X.WOL_OHS_Days
			, X.RPR_Revenue
			--, X.WOL_Unit_Days
			, STUFF((SELECT CHAR(10) + REPLACE(WOL_Description, 'Audio ', '') + '-' + CONVERT(varchar(10), Test_CT)
					FROM
					(
						SELECT	DISTINCT W.[Work Order No_] AS WO_No
								, CASE	WHEN W.No_ IN ('00010', '00023') THEN 'Paper Questionnaire' 
										WHEN W.No_ IN ('10072') THEN 'Vision'
										WHEN W.No_ IN ('00020') THEN 'PFT,BP,Pulse'
										ELSE W.Description END	AS WOL_Description
								, CONVERT(INT, COALESCE(NULLIF(W.[No_ Completed], 0), NULLIF(W.invoice_ready, 0), NULLIF(W.[No_ Serviced], 0), NULLIF(W.[No_ Scheduled], 0))) AS  Test_CT
						FROM dbo.[Examinetics$Work Order Line] W
						WHERE W.[Work Order No_] = X.WO_No
							AND W.TYPE IN ('PANEL')
							AND W.Description LIKE 'Audio%'

						UNION ALL
						SELECT	DISTINCT W.[Work Order No_] AS WO_No
								, CASE WHEN W.No_ IN ('1650', '1651') THEN 'PFT'
										WHEN W.No_ IN ('2351', '2391') THEN 'Vitals' ELSE W.Description END	AS WOL_Description
								, CONVERT(INT, COALESCE(NULLIF(W.[No_ Completed], 0), NULLIF(W.invoice_ready, 0), NULLIF(W.[No_ Serviced], 0), NULLIF(W.[No_ Scheduled], 0))) AS  Test_CT
						FROM dbo.[Examinetics$Work Order Line] W
						WHERE W.[Work Order No_] = X.WO_No
							AND W.TYPE IN ('TEST')
							AND W.No_ NOT IN ('1804', '1805', '1810', '5090')
							AND W.Description LIKE 'Audio%'
					) A
					ORDER BY WOL_Description + '-' + CONVERT(varchar(10), Test_CT)
					FOR XML PATH('')),1,1,'') AS Audio_Test_Category

			, STUFF((SELECT CHAR(10) + WOL_Description + '-' + CONVERT(varchar(10), Test_CT)
					FROM
					(
						SELECT	DISTINCT W.[Work Order No_] AS WO_No
								, CASE	WHEN W.No_ IN ('00010', '00023') THEN 'Paper Questionnaire' 
										WHEN W.No_ IN ('00024') THEN 'Online Questionnaire'
										WHEN W.No_ IN ('10072') THEN 'Vision'
										WHEN W.No_ IN ('00020') THEN 'PFT,BP,Pulse'
										ELSE W.Description END	AS WOL_Description
								, CONVERT(INT, COALESCE(NULLIF(W.[No_ Completed], 0), NULLIF(W.invoice_ready, 0), NULLIF(W.[No_ Serviced], 0), NULLIF(W.[No_ Scheduled], 0))) AS  Test_CT
						FROM dbo.[Examinetics$Work Order Line] W
						WHERE W.[Work Order No_] = X.WO_No
							AND W.TYPE IN ('PANEL')
							AND (W.Description NOT LIKE 'Audio%' AND W.Description NOT LIKE 'Port%')

						UNION ALL
						SELECT	DISTINCT W.[Work Order No_] AS WO_No
								, CASE WHEN W.No_ IN ('1650', '1651') THEN 'PFT'
										WHEN W.No_ IN ('2351', '2391') THEN 'Vitals' ELSE W.Description END	AS WOL_Description
								, CONVERT(INT, COALESCE(NULLIF(W.[No_ Completed], 0), NULLIF(W.invoice_ready, 0), NULLIF(W.[No_ Serviced], 0), NULLIF(W.[No_ Scheduled], 0))) AS  Test_CT
						FROM dbo.[Examinetics$Work Order Line] W
						WHERE W.[Work Order No_] = X.WO_No
							AND W.TYPE IN ('TEST')
							AND W.No_ NOT IN ('1804', '1805', '1810', '5090')
							AND (W.Description NOT LIKE 'Audio%' AND W.Description NOT LIKE 'Port%')
					) A
					ORDER BY WOL_Description + '-' + CONVERT(varchar(10), Test_CT)
					FOR XML PATH('')),1,1,'') AS SS_Test_Category

			--, X.IsAudioPanel
			, CASE WHEN X.Multi_Tech > 1 THEN 'X' END AS Multi_Tech
			, CASE WHEN X.NUT <> 0 THEN 'X' END AS NUT
			--, CASE WHEN COALESCE(NULLIF(X.WOL_OHS_Days, 0.5), 1.0) = 0 THEN X.RPR_Revenue ELSE X.RPR_Revenue / COALESCE(NULLIF(X.WOL_OHS_Days, 0.5), 1.0) END AS Revenue_Per_Day
		
			, STUFF((SELECT DISTINCT '|' + No_
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
					WHERE [Work Order No_] = X.WO_No
						AND Type = 2
						AND Purpose = 'SHIFT'
						AND No_ <> ''
					FOR XML PATH('')),1,1,'') AS Unit
		
			, STUFF((SELECT DISTINCT '|' + Description
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
					WHERE [Work Order No_] = X.WO_No
						AND Type = 1
						AND Purpose = 'SHIFT'
						AND No_ <> ''
					FOR XML PATH('')),1,1,'') Tech


			-- Previous Work Order Info
			, X.Prev_WO_No
			, Prev_WO_No.Prev_WO_Status
			, Prev_WO_No.Prev_Period_Name
			, Prev_WO_No.Prev_Period_No
			, Prev_WO_No.Prev_Service_Start_Date
			, Prev_WO_No.PREV_OHS_Days

			, STUFF((SELECT CHAR(10) + REPLACE(WOL_Description, 'Audio ', '') + '-' + CONVERT(varchar(10), Test_CT)
					FROM
					(
						SELECT	DISTINCT W.[Work Order No_] AS WO_No
								, CASE	WHEN W.No_ IN ('00010', '00023') THEN 'Paper Questionnaire' 
										WHEN W.No_ IN ('10072') THEN 'Vision'
										WHEN W.No_ IN ('00020') THEN 'PFT,BP,Pulse'
										ELSE W.Description END	AS WOL_Description
								, CONVERT(INT, COALESCE(NULLIF(W.[No_ Completed], 0), NULLIF(W.invoice_ready, 0), NULLIF(W.[No_ Serviced], 0), NULLIF(W.[No_ Scheduled], 0))) AS  Test_CT
						FROM dbo.[Examinetics$Work Order Line] W
						WHERE W.[Work Order No_] = X.Prev_WO_No
							AND W.TYPE IN ('PANEL')
							AND W.[No_ Completed] > 0
							AND W.Description LIKE 'Audio%'

						UNION ALL
						SELECT	DISTINCT W.[Work Order No_] AS WO_No
								, CASE WHEN W.No_ IN ('1650', '1651') THEN 'PFT'
										WHEN W.No_ IN ('2351', '2391') THEN 'Vitals' ELSE W.Description END	AS WOL_Description
								, CONVERT(INT, COALESCE(NULLIF(W.[No_ Completed], 0), NULLIF(W.invoice_ready, 0), NULLIF(W.[No_ Serviced], 0), NULLIF(W.[No_ Scheduled], 0))) AS  Test_CT
						FROM dbo.[Examinetics$Work Order Line] W
						WHERE W.[Work Order No_] = X.Prev_WO_No
							AND W.TYPE IN ('TEST')
							AND W.No_ NOT IN ('1804', '1805', '1810', '5090')
							AND W.Description LIKE 'Audio%'
					) A
					ORDER BY WOL_Description + '-' + CONVERT(varchar(10), Test_CT)
					FOR XML PATH('')),1,1,'') AS Audio_PREV_Test_Category

			, STUFF((SELECT CHAR(10) + WOL_Description + '-' + CONVERT(varchar(10), Test_CT)
					FROM
					(
						SELECT	DISTINCT W.[Work Order No_] AS WO_No
								, CASE	WHEN W.No_ IN ('00010', '00023') THEN 'Paper Questionnaire' 
										WHEN W.No_ IN ('00024') THEN 'Online Questionnaire'
										WHEN W.No_ IN ('10072') THEN 'Vision'
										WHEN W.No_ IN ('00020') THEN 'PFT,BP,Pulse'
										ELSE W.Description END	AS WOL_Description
								, CONVERT(INT, COALESCE(NULLIF(W.[No_ Completed], 0), NULLIF(W.invoice_ready, 0), NULLIF(W.[No_ Serviced], 0), NULLIF(W.[No_ Scheduled], 0))) AS  Test_CT
						FROM dbo.[Examinetics$Work Order Line] W
						WHERE W.[Work Order No_] = X.Prev_WO_No
							AND W.TYPE IN ('PANEL')
							AND (W.Description NOT LIKE 'Audio%' AND W.Description NOT LIKE 'Port%')

						UNION ALL
						SELECT	DISTINCT W.[Work Order No_] AS WO_No
								, CASE WHEN W.No_ IN ('1650', '1651') THEN 'PFT'
										WHEN W.No_ IN ('2351', '2391') THEN 'Vitals' ELSE W.Description END	AS WOL_Description
								, CONVERT(INT, COALESCE(NULLIF(W.[No_ Completed], 0), NULLIF(W.invoice_ready, 0), NULLIF(W.[No_ Serviced], 0), NULLIF(W.[No_ Scheduled], 0))) AS  Test_CT
						FROM dbo.[Examinetics$Work Order Line] W
						WHERE W.[Work Order No_] = X.Prev_WO_No
							AND W.TYPE IN ('TEST')
							AND W.No_ NOT IN ('1804', '1805', '1810', '5090')
							AND (W.Description NOT LIKE 'Audio%' AND W.Description NOT LIKE 'Port%')
					) A
					ORDER BY WOL_Description + '-' + CONVERT(varchar(10), Test_CT)
					FOR XML PATH('')),1,1,'') AS SS_PREV_Test_Category
			
			, STUFF((SELECT DISTINCT CHAR(10) + CONVERT(VARCHAR(1), DATEPART(WEEKDAY, Date)) + LEFT(DATENAME(WEEKDAY, Date), 3) + ' ' + CONVERT(VARCHAR(5), screening_start, 114) + '-' + CONVERT(VARCHAR(5), screening_stop, 114)
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
					WHERE [Work Order No_] = X.Prev_WO_No
						AND Type = 1
						AND Purpose = 'SHIFT'
						AND No_ <> ''
					ORDER BY CHAR(10) + CONVERT(VARCHAR(1), DATEPART(WEEKDAY, Date)) + LEFT(DATENAME(WEEKDAY, Date), 3) + ' ' + CONVERT(VARCHAR(5), screening_start, 114) + '-' + CONVERT(VARCHAR(5), screening_stop, 114)
					FOR XML PATH('')),1,1,'') AS PREV_Screening_Times

			, STUFF((SELECT CHAR(10) + Comment
					FROM dbo.[Examinetics$Work Order Comment]
					WHERE [Document No_] = X.WO_No
						AND Code = 'SALUX POSTPONED'
					FOR XML PATH('')),1,1,'') AS SaluxPostponedComments

			-- Contact Info
			, X.Site_Contact_No
			, X.SiteCoord_Name
			, X.SiteCoord_Address
			, X.SiteCoord_CSZ
			, X.SiteCoord_Phone
			, X.SiteCoord_Email
			, X.Program_Contact_No

			-- Salux Testing Options
			, X.[4-Days]
			, X.[6-Days]
			, X.[8-Days]
			, X.MIN_Testing_Days
			--, CASE WHEN MIN_Testing_Days = [4-Days] THEN 'Yellow' END AS [Salux_4-Days_Highlight]
			, CASE WHEN MIN_Testing_Days > 0 AND MIN_Testing_Days <> [4-Days] AND MIN_Testing_Days = [6-Days] THEN 'Yellow' END AS [Salux_6-Days_Highlight]
			, CASE WHEN MIN_Testing_Days > 0 AND MIN_Testing_Days <> [4-Days] AND MIN_Testing_Days <> [6-Days] AND MIN_Testing_Days = [8-Days] THEN 'Yellow' END AS [Salux_8-Days_Highlight]
			, X.[4-Cost]
			, X.[6-Cost]
			, X.[8-Cost]
			, X.MIN_Cost
			, CASE WHEN MIN_Cost > 0 AND MIN_Cost = [4-Cost] THEN 'Yellow'	END AS [Salux_4-Cost_Highlight]
			, CASE WHEN MIN_Cost > 0 AND MIN_Cost = [6-Cost] THEN 'Yellow'	END AS [Salux_6-Cost_Highlight]
			, CASE WHEN MIN_Cost > 0 AND MIN_Cost = [8-Cost] THEN 'Yellow'	END AS [Salux_8-Cost_Highlight]


			-- Warning Information
			, X.Warning_Chkd_Date
			, X.Warning_Chkd_By
			, X.Warning_Flag
			, X.Warning_Reason
			, CASE WHEN X.Warning_Flag = 1 THEN 'HIGH'
					WHEN DATEDIFF(MONTH, Prev_WO_No.Prev_Service_Start_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) >= 13 AND X.WO_Status = 'OPEN' THEN 'MEDIUM'
					ELSE 'LOW' END AS Risk_Level
			, CASE WHEN X.Warning_Flag = 1 THEN 'Red'
					WHEN DATEDIFF(MONTH, Prev_WO_No.Prev_Service_Start_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) >= 13 AND X.WO_Status = 'OPEN' THEN 'Yellow' END AS Risk_Level_Color
			
			-- Other Information
			, X.Company_No
			, X.Company_Name
			, X.Regulatory_Agency
			, X.WO_Source
			, X.Creation_Date
			, X.Contract_No
			, X.Expired_Date
			, X.WO_Error
			, X.Credit_Hold
			, NULLIF(STUFF((SELECT CHAR(10) + comment
							FROM dbo.[Examinetics$Work Order Comment]
							WHERE [Document No_] = X.WO_No
								AND inactive = 0 
								AND code = 'SSER'
							FOR XML PATH('')),1,1,''
							), '') AS SSER_Comment

	FROM
	(
		SELECT	-- General Info
				WOH.[Account Administrator]	AS CSC_LNF_Name
				, RM.name					AS Region_Name
				, RM.type					AS Region_Type
				, D.AccountingPeriodName	AS Period_Name
				, D.AccountingPeriodNumber	AS Period_No
				, 'P' + CONVERT(VARCHAR(2), AccountingPeriodNumber)  
					+ ' Wk'	+ CONVERT(VARCHAR(2), DENSE_RANK() OVER (PARTITION BY AccountingPeriodName ORDER BY WeekOf)) AS Pd_Wk

				-- Facility Info
				, WOH.[Customer No_]		AS Customer_No
				, WOH.[Customer Name]		AS Customer_Name
				, WOH.[Service Address]		AS Customer_Address
				, WOH.[Service City]		AS Customer_City
				, WOH.[Service State]		AS Customer_State
				, WOH.[Service Post Code]	AS Customer_ZipCode

				-- Work Order Info
				, WOH.No_					AS WO_No
				, S.WO_Status				AS WO_Status
				, WOH. [Reason Code]		AS Lost_Reason
				, CASE WHEN OD.Customer_No IS NOT NULL THEN 'Yes' END AS ON_DEMAND_Integrated
				, NULLIF(WOH.date_booked, '17530101')	AS Date_Booked

				, NULLIF(WOH.plan_approved_by, '')	AS Plan_Approved
				, NULLIF(WOH.date_shipped, '17530101') AS Ship_Date

				, WOH.[Service Start Date]	AS Service_Start_Date
				, WOH.[Service End Date]	AS Service_End_Date
				, WOH.service_type			AS Service_Type
				, WOL1.WOL_OHS_Days			AS WOL_OHS_Days
				, WOL1.WOL_Unit_Days		AS WOL_Unit_Days
				, WOL.isAudioPanel			AS IsAudioPanel
				, COALESCE(RSE.Tech_CT, 0)	AS Multi_Tech
				, WOH.NUT_program			AS NUT
				, CASE	WHEN WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO', 'COTTON DUST')
						THEN CONVERT(DEC(10,2), ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON'), 2))
						ELSE CONVERT(DEC(10,2), ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0), 2)) END AS RPR_Revenue

				-- Previous Work Order Info
				, COALESCE((SELECT No_ FROM dbo.[Examinetics$Work Order Header] WHERE No_ = WOH.[Prior Work Order No_] AND service_type = WOH.service_type)
					--NULLIF(WOH.[Prior Work Order No_], '')
						, (	SELECT	TOP 1 A.No_ 
							FROM dbo.[Examinetics$Work Order Header] A 
								INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
							WHERE S1.WO_Status = 'CLOSED'
								AND A.[Customer No_] = WOH.[Customer No_]
								AND A.service_type = WOH.service_type
								AND A.[Service Start Date] < WOH.[Service Start Date]
								AND (YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]) - 1
									OR YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]))
								AND A.variance <> 'MAKEUP'
							ORDER BY A.[Service Start Date] DESC)) AS Prev_WO_No




				-- Contact Info
				, CUST.[Site Contact No_]		AS Site_Contact_No
				, CON.SiteCoord_Name			AS SiteCoord_Name
				, CON.SiteCoord_Address			AS SiteCoord_Address
				, CON.SiteCoord_CSZ				AS SiteCoord_CSZ
				, CON.SiteCoord_phone			AS SiteCoord_phone
				, CON.SiteCoord_email			AS SiteCoord_email
				, PGM.[Program Contact No_]		AS Program_Contact_No

				-- Salux Testing Options
				, R.[4-Days]
				, R.[6-Days]
				, R.[8-Days]
				, R.MIN_Testing_Days
				, R.[4-Cost]
				, R.[6-Cost]
				, R.[8-Cost]
				, R.MIN_Cost
				
				-- Warning Information
				, NULLIF(WOH.warning_chkd_date, '1/1/1753')	AS Warning_Chkd_Date
				, NULLIF(WOH.warning_chkd_by, '')			AS Warning_Chkd_By
				, NULLIF(WOH.warning_flag, 0)				AS Warning_Flag
				, NULLIF(WOH.warning_reason, '')			AS Warning_Reason
				
				-- Other Information
				, C.[Company No_]				AS Company_No
				, C.[Company Name]				AS Company_Name
				, C.regulatory_agency			AS Regulatory_Agency
				, CASE WHEN WOH.Source = '' THEN 'EXAMINETICS' ELSE WOH.Source END AS WO_Source
				, WOH.[Creation Date]			AS Creation_Date
				, CTR.contract_no				AS Contract_No
				, CTR.end_date					AS Expired_Date
				, CUST.[Credit Limit (LCY)]		AS Credit_Hold

				, CASE	WHEN S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'LOST', 'CANCELLED') 
						THEN MIS_Reports.dbo.uf_NAV_WO_ErrorCheck(WOH.No_, NULL, WOH.service_type) END AS WO_Error
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = WOH.[Service Start Date]
			LEFT OUTER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, SUM(CASE	WHEN ISNUMERIC([No_]) = 1 AND [No_] > 0 AND [No_] < 8 THEN 0 
										WHEN ISNUMERIC([No_]) = 1 AND [No_] > 7 THEN 1
										WHEN ISNULL([No_],'NO TEST') <> 'NO TEST' THEN 1 ELSE 1 END) AS isAudioPanel
					FROM dbo.[Examinetics$Work Order Line]
					WHERE Type IN ('Panel', 'Test')
					GROUP BY [Work Order No_]
				) WOL ON WOL.WO_No = WOH.No_
			INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
			INNER JOIN dbo.[Examinetics$Customer] CUST ON CUST.No_ = WOH.[Customer No_]
			INNER JOIN dbo.Examinetics$Contract CTR ON CTR.contract_no = WOH.contract_no
			LEFT OUTER JOIN dbo.[Examinetics$region_mgmt] RM ON RM.region_no = WOH.region_no

			-- On Demand Program Site Contact
			LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$EXM_SaluxCustomerProgram PGM ON PGM.[Work Order No_] = WOH.no_

			-- Site Contact
			LEFT OUTER JOIN
				(
					SELECT	C1.No_					AS Contact_No 
							, CASE	WHEN S.Description <> '' 
								THEN S.Description + ' ' + C1.[Name] 
								ELSE C1.[Name] END	AS SiteCoord_Name
							, C1.Address			AS SiteCoord_Address
							, COALESCE(C1.[City], '') + CASE WHEN COALESCE(C1.[City], '') = '' THEN COALESCE(C1.[County], '')  ELSE ', ' + COALESCE(C1.[County], '') END + ' ' + COALESCE([Post Code], '') AS SiteCoord_CSZ 
							, C1.[Phone No_]		AS SiteCoord_phone
							, C1.[E-Mail]			AS SiteCoord_email
					FROM dbo.Examinetics$Contact C1
						LEFT OUTER JOIN dbo.Examinetics$Salutation S ON S.Code = C1.[Salutation Code]
				) CON ON CON.Contact_No = CUST.[Site Contact No_]

			-- WOH Prior WOs
			LEFT OUTER JOIN
				(
					SELECT	A.No_ AS WO_No
							, A.service_type
					FROM dbo.[Examinetics$Work Order Header] A
						INNER JOIN dbo.uv_WO_Status B ON B.WO_No = A.No_
					WHERE B.WO_Status NOT IN ('LOST', 'CANCELLED')
				) SP ON SP.WO_No = WOH.[Prior Work Order No_]
					AND SP.service_type	 = WOH.service_type

			-- WOL_OHS_Days & WOL_Unit_Days
			LEFT OUTER JOIN dbo.uv_WOL_OHS_Unit_Days WOL1 ON WOL1.WO_No = WOH.No_

			LEFT OUTER JOIN
				(
					SELECT [Work Order No_] AS WO_No
							, COUNT(DISTINCT No_) AS Tech_CT
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
					WHERE Type = 1
						AND Purpose = 'SHIFT'
						AND No_ <> ''
					GROUP BY [Work Order No_]
				) RSE ON RSE.WO_No = WOH.No_
		
			-- Salux_FlowRates
			LEFT OUTER JOIN
				(
					SELECT	WO_No
							, SUM(CASE WHEN PersonFlow = 4 THEN Testing_Days ELSE 0 END) AS [4-Days]
							, SUM(CASE WHEN PersonFlow = 6 THEN Testing_Days ELSE 0 END) AS [6-Days]
							, SUM(CASE WHEN PersonFlow = 8 THEN Testing_Days ELSE 0 END) AS [8-Days]
							, MIN(Testing_Days)				AS MIN_Testing_Days
							, SUM(CASE WHEN PersonFlow = 4 THEN Cost * Testing_Days ELSE 0 END) AS [4-Cost]
							, SUM(CASE WHEN PersonFlow = 6 THEN Cost * Testing_Days ELSE 0 END) AS [6-Cost]
							, SUM(CASE WHEN PersonFlow = 8 THEN Cost * Testing_Days ELSE 0 END) AS [8-Cost]
							, MIN(Cost * Testing_Days)			AS MIN_Cost
					FROM
					(
						SELECT	WO_No
								, PersonFlow
								, product_no
								, CONVERT(INT, CEILING(ROUND((((((X.No_Scheduled * 1.0) / X.PersonFlow) * X.FlowRate) / 60) / 8), 1))) AS Testing_Days
								, Price + Surcharge_Price AS Cost
						FROM
						(
							SELECT WOH.No_					AS WO_No
									, WOL.No_				AS WOL_No
									, WOL.[No_ Scheduled]	AS No_Scheduled									
									, FR.PersonFlow
									, FR.FlowRate
									, P.product_no
									, WOH.Contract_No
									, CONVERT(INT, P.price) AS Price
									, CONVERT(INT, SUR.SUR_Price) AS Surcharge_Price
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
								INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																						AND WOL.Type = 'PANEL'
																						AND CHARINDEX('Audio', WOL.Description) > 0
								LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Pricing P ON P.contract_no = WOH.contract_no
																			AND P.type = 'CHARGE'
																			AND P.product_no IN ('DAY- 4SALUX / CONF', 'DAY- 6SALUX / CONF', 'DAY- 8SALUX / CONF')
								LEFT OUTER JOIN 
									(
										SELECT	[Work Order No_] AS WO_No
												, SUM(price) AS SUR_Price
										FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
										WHERE type = 'CHARGE'
											AND No_ IN ('OT RATE', 'SAFETY SANI FUEL', 'SURCHARGE ROUTED')
										GROUP BY [Work Order No_]
									) SUR ON SUR.WO_No = WOH.No_
								INNER JOIN MIS_Reports.dbo.uv_NAV_Salux_FlowRates FR ON FR.Panel = WOL.No_ COLLATE Latin1_General_100_CI_AS
																				AND ((FR.PersonFlow = 4 AND P.product_no = 'DAY- 4SALUX / CONF')
																					OR (FR.PersonFlow = 6 AND P.product_no = 'DAY- 6SALUX / CONF')
																					OR (FR.PersonFlow = 8 AND P.product_no = 'DAY- 8SALUX / CONF'))
						) X
					) X1
					GROUP BY WO_No
				) R ON R.WO_No = WOH.No_
	
			-- All WOs with region type is ON-DEMAND INTEGRATED
			LEFT OUTER JOIN
				(
					SELECT DISTINCT WOH.[Customer No_]	AS Customer_No
						--, WOH.[Service Start Date]
						--, WOH.[Service End Date]
						, WOH.[Account Administrator]  AS CSC
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$EXM_SaluxCustomerProgram SCP ON SCP.[Work Order No_] = WOH.no_
					WHERE SCP.[Tier Level] IN ('TIER 6', 'TIER 7')
						AND S.WO_Status NOT IN ('LOST', 'CANCELLED') --, 'CLOSED')
						AND WOH.region_no = '101017' -- ON DEMAND INTEGRATED
				) OD ON OD.Customer_No = WOH.[Customer No_]
					AND OD.CSC = WOH.[Account Administrator]

		WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
			--AND S.WO_status NOT IN ('LOST', 'CANCELLED')
			AND ((('OPEN' IN (@PARM_WO_Status) AND S.WO_Status = 'OPEN') OR ('OPEN' IN (@PARM_WO_Status) AND RM.name = 'ON DEMAND INTEGRATED' AND NULLIF(WOH.date_shipped, '17530101') IS NULL)) 
				OR S.WO_Status IN (@PARM_WO_Status))
			--AND WOH.[Account Administrator] IN (@PARM_CSC)
			AND WOH.service_type IN (@PARM_SERVICES)
			AND COALESCE(NULLIF(WOH.Source, ''), 'EXAMINETICS')  IN (@PARM_SOURCE)
			AND (WOH.[New Customer] = @PARM_NEW_CUSTOMER OR @PARM_NEW_CUSTOMER = 'ALL')
			AND COALESCE(WOH.warning_reason, '') IN (@PARM_WARN)
			 AND (CUST.[Credit Limit (LCY)] <> 0 AND @PARM_CREDITHOLD = 1
				OR CUST.[Credit Limit (LCY)] = 0 AND @PARM_CREDITHOLD = 0
				OR @PARM_CREDITHOLD IS NULL)
	) X
		-- Prior Years WOL_OHS_Days
		LEFT OUTER JOIN
			(
				SELECT	Customer_No
						, WO_No AS Prev_WO_No
						, WO_Status	AS Prev_WO_Status
						, Period_Name	AS Prev_Period_Name
						, Period_No		AS Prev_Period_No
						, Service_Start_Date AS Prev_Service_Start_Date
						, CONVERT(DEC(10,1), SUM(PRIOR_OHS_Days))	AS Prev_OHS_Days
				FROM
				(
					SELECT	Customer_No
							, WO_No
							, WO_Status
							, Period_Name
							, Period_No
							, Service_Start_Date
							, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS PRIOR_OHS_Days
					FROM
					(
						SELECT	WOH.[Customer No_] AS Customer_No
								, WOH.No_ AS WO_No
								, S.WO_Status
								, WOH.[Service Start Date] AS Service_Start_Date
								, D.AccountingPeriodName	AS Period_Name
								, D.AccountingPeriodNumber	AS Period_No
								, WOL.No_ AS WOL_Item
								, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
													CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
														ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																	ELSE WOL.[No_ Completed] END END END
												, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
														WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
														WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
														WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
														WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
								, CHARGE.OHS_day AS Charge_OHS_day
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = WOH.[Service Start Date]
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
							AND S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'CANCELLED', 'LOST')
							AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO')
					) T
				) B	
				GROUP BY B.Customer_No
						, B.WO_No
						, B.WO_Status
						, B.Period_Name
						, B.Period_No
						, B.Service_Start_Date
			) Prev_WO_No ON Prev_WO_No.Prev_WO_No = X.Prev_WO_No

--select * from #TBL_FINAL WHERE WO_No = '639542'

SELECT	T.*
		, CASE WHEN DATEDIFF(DAY, Service_Start_Date, Expired_Date) <= 30 THEN 'Red' ELSE 'Black' END AS Expired_Days
		, CUS_CT.Cust_CT
		, SITE_CT.Site_CT
FROM #TBL_FINAL T
	INNER JOIN
		(
			SELECT	Customer_No
					, COUNT(Customer_No) AS Cust_CT
			FROM #TBL_FINAL
			GROUP BY Customer_No
		) CUS_CT ON CUS_CT.Customer_No = T.Customer_No
	INNER JOIN
		(
			SELECT	Site_Contact_No
					, COUNT(Site_Contact_No) AS Site_CT
			FROM #TBL_FINAL
			GROUP BY Site_Contact_No
		) SITE_CT ON SITE_CT.Site_Contact_No = T.Site_Contact_No
ORDER BY  CSC_LNF_Name
		, Customer_Name
		, Service_Start_Date
