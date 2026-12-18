--declare @PARM_WO varchar(20)

--set @PARM_WO = '332046'
--set @PARM_WO = '357797'
--set @PARM_WO = '334344'
/*
DECLARE @PARM_CLIENTID		VARCHAR(20)
DECLARE @PARM_FACILITYID	VARCHAR(20)

SET @PARM_CLIENTID		= '100968'
SET @PARM_FACILITYID	= '232639'


------------------------------------------------------------------------------------------------------------------------------
-- WO_Dime_Header
------------------------------------------------------------------------------------------------------------------------------
SELECT	CoInfo.No_																					AS CoInfo_CompanyNo
		, Nav_Reports.dbo.NAV_ContactName(Nav_Reports.dbo.NAV_ReportingParent(CoInfo.No_, 3), 0)	AS CoInfo_CompanyName
		, ConInfo.No_																				AS ConInfo_ContactNo
		, ConInfo.Name																				AS ConInfo_ContactName
		, WOH.No_																					AS WO_No
		, S.WO_Status																				AS WO_Status
		, YEAR(S.Service_Date)																		AS WO_Yr
		, S.Service_Date																			AS Service_Date
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.Examinetics$Contact ConInfo ON ConInfo.No_ = WOH.[Customer No_]
	INNER JOIN dbo.Examinetics$Contact CoInfo ON CoInfo.No_ = ConInfo.[Company No_]
WHERE WOH.[Customer No_] = @PARM_FACILITYID
	AND WOH.Service_Type = 'AUDIO'
	AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
ORDER BY S.Service_Date DESC
*/
/*
------------------------------------------------------------------------------------------------------------------------------
-- WO_Dime_CUST_Comments
------------------------------------------------------------------------------------------------------------------------------
DECLARE @PARM_FACILITYID	VARCHAR(20)
SET @PARM_FACILITYID	= '232639'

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
SET @ChildID =  @PARM_FACILITYID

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
		AND C.[Role] IN ('CRM', 'OHS')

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
/*
------------------------------------------------------------------------------------------------------------------------------
-- WO_Dime_Shifts
------------------------------------------------------------------------------------------------------------------------------
declare @PARM_WO	varchar(20)
set @PARM_WO	= '357797'

SELECT	WO_No
		, Shift_Date
		, DOW
		, Screen_Start
		, Screen_End
		, Break_Time
		, Break_Notes
		, timesTBD
FROM
(
	SELECT	DISTINCT RSE.[Work Order No_]		AS WO_No
			, CONVERT(DATE, RSE.Date)			AS Shift_Date
			, LEFT(DATENAME(dw, RSE.Date), 3)	AS DOW
			, RSE.[Screening_Start]				AS Screen_Start
			, RSE.[Screening_Stop]				AS Screen_End
			, RSE.break_time					AS Break_Time
			, RSE.break_notes					AS Break_Notes
			, WOH.[Final Screening Times TBD]	AS timesTBD
	FROM dbo.[Examinetics$Resource Schedule Entry] RSE
		 INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
	WHERE RSE.[Work Order No_] = @PARM_WO
		AND RSE.purpose = 'SHIFT'

	UNION ALL
	SELECT	'100000'	AS WO_No
			, NULL	AS Shift_Date
			, NULL	AS DOW
			, NULL	AS Screen_Start
			, NULL	AS Screen_End
			, NULL	AS Break_Time
			, NULL	AS Break_Notes
			, NULL	AS timesTBD
) X
ORDER BY Shift_Date
		, Screen_Start
*/

/*
------------------------------------------------------------------------------------------------------------------------------
-- WO_Dime_Services
------------------------------------------------------------------------------------------------------------------------------
declare @PARM_WO	varchar(20)
set @PARM_WO	= '357797'

SELECT  OS.abbreviation			AS Svc_Type
		, WOL. No_				AS Svc_ID
		, WOL.Description
		, WOL.[flowrate]		AS Flowrate
		, WOL.[No_ Scheduled]	AS Sched
		, WOL.[No_ Serviced]	AS Serv
		, WOL.[No_ Completed]	AS Comp
FROM dbo.[Examinetics$Work Order Line] WOL
	INNER JOIN dbo.Examinetics$Option_Settings OS ON OS.setting = WOL.Type
												AND OS.type = 'LINETYPE'
WHERE [Work Order No_] = @PARM_WO
	AND [Billing Option] <> 'CANCELLED'

*/

------------------------------------------------------------------------------------------------------------------------------
-- WO_Comments
------------------------------------------------------------------------------------------------------------------------------
declare @PARM_WO	varchar(20)
set @PARM_WO	= '332046'

SELECT	Role
		, Grp
		, Comment
		, Date
		, Creator
		, Format
		, Line_No
		, WO_No
FROM
	(
	SELECT	TOP (100) PERCENT WOC.Code	AS Role
			, WOC.[Group]				AS Grp
			, WOC.Comment				AS Comment
			, CONVERT(DATE, WOC.Date)	AS Date
			, WOC.Creator				AS Creator
			, WOC.Format				AS Format
			, WOC.[Line No_]			AS Line_No
			, WOH.No_					AS WO_No
			, WOC.[Document Line No_]	AS Doc_Line_No
	FROM dbo.[Examinetics$Work Order Comment] WOC
		INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = WOC.[Document No_]
	WHERE WOH.No_ = @PARM_WO
		AND WOC.Code NOT IN ('SYSTEM', 'IT')
		AND Inactive = 0

	UNION ALL
	SELECT	NULL	AS Role
			, NULL	AS Grp
			, NULL	AS Comment
			, NULL	AS Date
			, NULL	AS Creator
			, NULL	AS Format
			, NULL	AS Line_No
			, '100000'	AS WO_No
			, NULL	AS Doc_Line_No
) X
ORDER BY WO_No
		, Grp
		, Doc_Line_No
		, Date

		select distinct Code
		from dbo.[Examinetics$Work Order Comment]
		where Inactive = 0

