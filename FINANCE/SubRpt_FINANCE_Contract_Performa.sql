
DECLARE @PARM_ContractNum	VARCHAR(20)
DECLARE @PARM_CustomerNo	VARCHAR(20)
DECLARE @PARM_EVENTID		VARCHAR(20)
DECLARE @PARM_NeedPO		INT
DECLARE @PARM_Subscription	INT
DECLARE @PARM_OnDemand		INT

SET @PARM_ContractNum	= '162408'
SET @PARM_CustomerNo	= '303590'
SET @PARM_EVENTID		= '684017'
SET @PARM_NeedPO		= 0
SET @PARM_Subscription	= 1
SET @PARM_OnDemand		= 1

--=================================================================================================================================================
-- SubRpt_FINANCE_Contract_Performa in FINANCE_Contract_Detail report
--=================================================================================================================================================
DECLARE @PARM_START_YR INT
DECLARE @PARM_STOP_YR INT

SET @PARM_START_YR = (SELECT YEAR(start_date) FROM dbo.Examinetics$Contract WHERE Contract_No = @PARM_ContractNum)
SET @PARM_STOP_YR = (SELECT YEAR(end_date) FROM dbo.Examinetics$Contract WHERE Contract_No = @PARM_ContractNum)

DECLARE @PARM_YR INT
SET @PARM_YR = (SELECT YEAR(start_date) FROM dbo.Examinetics$Contract WHERE Contract_No = @PARM_ContractNum)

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
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS ON CUS.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
								AND WOC.[Customer No_] = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract CTR ON CTR.contract_no = WOH.contract_no
		INNER JOIN dbo.[Examinetics$User Setup] US 
			LEFT OUTER JOIN NET_INFO.dbo.EXM_AD_UserObject_Distinct AD ON AD.sAMAccountName = US.[User ID] COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.Examinetics$Employee E ON E.No_ = US.employee_no
		ON US.[User ID] = WOH.[Account Administrator]
	WHERE WOH.contract_no = @PARM_ContractNum
		AND WOH.[Customer No_] IN (@PARM_CustomerNo)
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
		AND ((WOH.service_type IN ('AUDIO', 'AUDIO NT', 'MMP', 'XRAY', 'ON DEMAND') AND @PARM_OnDemand = 1)
				OR (WOH.service_type IN ('AUDIO', 'AUDIO NT', 'MMP', 'XRAY') AND @PARM_OnDemand = 0))
		AND (YEAR(WOH.[Service Start Date]) BETWEEN @PARM_START_YR AND @PARM_STOP_YR
			OR YEAR(WOH.[Service End Date]) BETWEEN @PARM_START_YR AND @PARM_STOP_YR)
		AND ((WOH.No_ IN (@PARM_EVENTID) AND @PARM_Subscription = 0) OR @PARM_Subscription = 1)
		AND (((COALESCE(NULLIF(CTR.global_po_no, ''), NULLIF(WOC.Customer_PO, ''), NULLIF(CUS.cost_center, '')) IS NULL OR WOC.Customer_PO = 'COMMUNICATED') AND @PARM_NeedPO = 1)
				OR @PARM_NeedPO = 0)

SELECT	T.*
	, (SELECT SUM(WOL_TotalAmount) FROM #TBL_TEMP) AS WOL_GrandTotal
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