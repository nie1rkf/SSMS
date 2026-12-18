declare @PARM_WO varchar(20)

set @PARM_WO = '332046'
--set @PARM_WO = '357797'
--set @PARM_WO = '334344'
/*
------------------------------------------------------------------------------------------------------------------------------
-- WO_Dime_Header
------------------------------------------------------------------------------------------------------------------------------
SELECT WOH.No_																									AS WO_No
		, CoInfo.No_																							AS CoInfo_CompanyNo
		, Nav_Reports.dbo.NAV_ContactName(Nav_Reports.dbo.NAV_ReportingParent(CoInfo.No_, 3), 0)				AS CoInfo_CompanyName
		, NULLIF(ConInfo.[Facility No_], '')																	AS ConInfo_DivNo
		, Nav_Reports.dbo.NAV_ContactName(ConInfo.No_, 1)														AS ConInfo_DivName
		, ConInfo.No_																							AS ConInfo_ContactNo
		, ConInfo.Name																							AS ConInfo_ContactName
		, ConInfo.City																							AS ConInfo_City
		, ConInfo.County																						AS ConInfo_State
		, ConInfo.set_code																						AS ConInfo_SetCode
		, ConInfo.[Salesperson Code]																			AS ConInfo_Sales
		, ConInfo.Address																						AS Service_Address
		, ConInfo.[Address 2]																					AS Service_Address2
		, ConInfo.City																							AS Service_City
		, ConInfo.County																						AS Service_State
		, ConInfo.[Post Code]																					AS Service_Zip
		, WOH.[Account Administrator]																			AS WOH_AA
		, WOH.Source																							AS WOH_Source
		, WOH.[Primary Unit No_]																				AS Prime_Unit
		, S.Service_Start_Date																					AS Service_Start
		, S.Service_End_Date																					AS Service_End
		, ConInfo.regulatory_agency																				AS Reg_Agency
		, WOH.[Time Zone] AS Time_Zone
		, Nav_Reports.dbo.NAV_WO_Units(WOH.No_, NULL)															AS Multiple_Units

FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.Examinetics$Contact ConInfo ON ConInfo.No_ = WOH.[Customer No_]
	INNER JOIN dbo.Examinetics$Contact CoInfo ON CoInfo.No_ = ConInfo.[Company No_]
WHERE WOH.No_ = @PARM_WO
*/
/*
------------------------------------------------------------------------------------------------------------------------------
-- WO_Dime_CUST_Comments
------------------------------------------------------------------------------------------------------------------------------
DECLARE @TBL_ContactIDs TABLE
(
	ID			INT IDENTITY(1,1)
	, ContactID	VARCHAR(20)
	, OrgLevel	INT
)

DECLARE @TBL_WO_Comments TABLE
(
	ContactID	VARCHAR(20)
	, [Role]	VARCHAR(20)
	, Comment	VARCHAR(200)
	, Date		DATETIME
	, Creator	VARCHAR(65)
	, Format	VARCHAR(20)
)

DECLARE @ChildID		VARCHAR(20)
DECLARE @ParentID		VARCHAR(20)
DECLARE @OrgLevels		INT
DECLARE @StopIteration	BIT

--Build the parent table
SET @StopIteration = 0
SET @ChildID = (SELECT TOP 1 [Customer No_] FROM dbo.[Examinetics$Work Order Customers]	WHERE [Work Order No_] = @PARM_WO)

WHILE @StopIteration <> 1
	BEGIN
		SET @ParentID = (	
							SELECT TOP (1) CASE WHEN [Facility No_] <> '' THEN [Facility No_] ELSE [Company No_] END AS parent_number
							FROM dbo.Examinetics$Contact
							WHERE No_ = @ChildID
								AND Inactive = 0
						)
		INSERT INTO @TBL_ContactIDs
			VALUES (@ChildID, 0)
		IF @ParentID = @ChildID
			SET @StopIteration = 1
		SET @ChildID = @ParentID
	END

SET @OrgLevels = (SELECT COUNT(*) FROM @TBL_ContactIDs)

UPDATE @TBL_ContactIDs
SET OrgLevel = @OrgLevels - ID

--SELECT * FROM @TBL_ContactIDs

--If the WO Header ReviewCustomerComments is not set, then delete and hierarchy records not directly related to the WO Customers.
DECLARE @ReviewCustomerComments TINYINT
SET @ReviewCustomerComments =	(
									SELECT TOP 1 [Review Customer Comments] 
									FROM dbo.[Examinetics$Work Order Header] 
									WHERE No_ = @PARM_WO
								)

IF @ReviewCustomerComments = 0
BEGIN
	DELETE @TBL_ContactIDs 
	WHERE ContactID NOT IN (
							SELECT [Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS AS ContactID
							FROM dbo.[Examinetics$Work Order Customers]
							WHERE [Work Order No_] = @PARM_WO
							) 
END

--Return the relevant comments.
INSERT INTO @TBL_WO_Comments
	SELECT	T.ContactID
			, C.[Role]
			, C.Comment
			, NULLIF(CONVERT(DATE, C.Date), '1/1/1753') AS Date 
			, C.Creator
			, C.Format
	FROM @TBL_ContactIDs T
		LEFT OUTER JOIN dbo.[Examinetics$Comment Line] C ON C.No_ = T.ContactID COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE C.Inactive = 0
		AND LTRIM(RTRIM(Comment)) <> ''
		AND C.[Role] = 'CRM'

IF (SELECT COUNT(*) FROM @TBL_WO_Comments) > 0
BEGIN
	SELECT *
	FROM @TBL_WO_Comments
	ORDER BY DATE DESC
END
ELSE
BEGIN
	SELECT '100000' AS ContactID	
		, NULL AS [Role]	
		, NULL AS Comment	
		, NULL AS Date		
		, NULL AS Creator	
		, NULL AS Format	

END

*/

------------------------------------------------------------------------------------------------------------------------------
-- WO_Dime_WO_Comments
------------------------------------------------------------------------------------------------------------------------------
SELECT	WO_CommLines.Code AS Role
		, WO_CommLines.Comment 
		, CONVERT(DATE, WO_CommLines.Date) AS Date
		, WO_CommLines.Creator
		, WO_CommLines.Format
		, WO_CommLines.[Document Line No_]	AS DOC_Line
FROM dbo.[Examinetics$Work Order Header] WOH
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Comment] WO_CommLines ON WO_CommLines.[Document No_] = WOH.No_
																	AND WO_CommLines.Inactive = 0
																	--AND WO_CommLines.Code = 'CRM'
WHERE WOH.No_ = @PARM_WO
ORDER BY WOH.No_
		, WO_CommLines.[Group]
		, WO_CommLines.[Document Line No_]
		, CONVERT(DATE, WO_CommLines.Date)

/*
------------------------------------------------------------------------------------------------------------------------------
-- WO_Dime_Shifts
------------------------------------------------------------------------------------------------------------------------------
SELECT	DISTINCT WOH.No_	AS WO_No
		, RSE.[Shift Code] AS Shift_ID
		, CONVERT(DATE, RSE.Date) AS Shift_Date
		, RSE.[Start Time] AS Shift_Start
		, RSE.[Stop Time] AS Shift_End
		, RSE.Duration AS Dur
		, RSE.[Screening_Start] AS Screen_Start
		, RSE.[Screening_Stop] AS Screen_End
		, RSE.break_notes AS Break_Notes
		, RSE.purpose AS Travel
		, RSE.Mileage AS Miles
		, COALESCE(WOL.flowrate, '') AS flowrate
		, RSE.break_time AS Break_Time
		, WOH.[Final Screening Times TBD] AS timesTBD
FROM dbo.[Examinetics$Work Order Header] WOH
	LEFT OUTER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = RSE.[Work Order No_]
														AND WOL.[Shift Code] = RSE.[Shift Code]
WHERE WOH.No_ = @PARM_WO
ORDER BY Shift_Date
		, Shift_Start
*/
/*
------------------------------------------------------------------------------------------------------------------------------
-- WO_Dime_Services
------------------------------------------------------------------------------------------------------------------------------
SELECT  NAV_reports.dbo.NAV_OptionSetting2Text('LINETYPE', Type , 1) AS Svc_Type
		, No_				AS Svc_ID
		, Description
		, [Customer No_]	AS Cust_No 
		, [Customer Name]	AS Cust_Name
		, [flowrate]		AS Flowrate
		, Price				AS Price
		, NAV_reports.dbo.NAV_OptionSetting2Text('BILLING', [Billing Option], 1) AS Bill_option
		, [Billing Option]	AS Actual_Bill_Option
		, [No_ Scheduled]	AS Sched
		, [No_ Serviced]	AS Serv
		, [No_ Completed]	AS Comp
		, Amount			AS Amount
FROM dbo.[Examinetics$Work Order Line]
WHERE [Work Order No_] = @PARM_WO
	AND [Billing Option] <> 'CANCELLED'
*/