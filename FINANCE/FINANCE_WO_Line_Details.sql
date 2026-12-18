
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_CO_NO	VARCHAR(12)
DECLARE @PARM_SERVICETYPE	VARCHAR(20)
DECLARE @PARM_WOLNo	VARCHAR(20)

SET @PARM_START	= '12/31/2022'
SET @PARM_STOP	= '12/31/2023'
--SET @PARM_CO_NO = '110390'
SET @PARM_SERVICETYPE = 'AUDIO'
SET @PARM_WOLNo	= ''

SELECT	CO.[Company No_]			AS Company_No
	, CO.[Company Name]		AS Company_Name
	, WOH.[Customer No_]		AS Customer_No
	, CO.Name			AS Customer_Name
	, WOH.[Service City]			AS City
	, WOH.[Service State]		AS ST
	, WOH.[Service Start Date] 		AS Service_Start_Date
      	, WOH.[Service End Date]		AS Service_End_Date
	, S.WO_Status			AS WO_Status
	, WOH.[No_]			AS WO_No
	, WOH.service_type			AS Service_Type
	, WOL.division_code			AS Division_Code
	, WOL.department_code		AS Department_Code
	, WOL.gl_account_no		AS GL_Account_No
	, WOL.[Invoice No_]			AS Invoice_No
	, SIH.[Posting Date]			AS INV_Posting_Date
	, WOL.Type			AS WOL_Type
	, WOL.No_			AS WOL_No
	, WOL.Description			AS WOL_Desc
	, CONVERT(INT, WOL.[No_ Scheduled])	AS WOL_Sched
	, CONVERT(INT, WOL.[No_ Serviced])	AS WOL_Serviced
	, WOL.[Billing Option]		AS Billing_Option
	, CONVERT(DEC(10,2), WOL.Price)	AS WOL_Price
	, CONVERT(DEC(10,2), WOL.Amount)	AS WOL_Amount
	, WOH.min_unit_required		AS Min_Unit_Required
	, CONVERT(DEC(10,1), WOH.required_techs)	AS Required_Techs
	, CONVERT(DEC(10,1), WOH.required_days)	AS Required_Days
FROM dbo.[Examinetics$Contact] CO
	INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.[Customer No_] = CO.No_
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL 
		LEFT OUTER JOIN dbo.[Examinetics$Sales Invoice Header] SIH ON SIH.[No_] = WOL.[Invoice No_]
			ON WOL.[Work Order No_] =  WOH.[No_]
WHERE (WOH.[Service Start Date] >= @PARM_START AND WOH.[Service Start Date] <= @PARM_STOP)
--	AND CO.Inactive = 0
--	AND	WOH.[Status] <> 'LOST'
	--AND WOH.service_type IN (@PARM_SERVICETYPE)
	AND	(CO.[Company No_] = @PARM_CO_NO OR @PARM_CO_NO IS NULL)
	AND (WOL.No_ = @PARM_WOLNo OR @PARM_WOLNo = '')
ORDER BY CO.[Company No_]
		, WOH.[Customer No_]
		, WOH.[Service Start Date]
