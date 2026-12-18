declare @PARM_WO	varchar(20)
declare @PARM_Role	varchar(20)

set @PARM_WO = '470725'
set @PARM_Role = 'OHS'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No	VARCHAR(20)
)

INSERT INTO #TBL_TEMP
select WOH.No_ AS WO_No
from dbo.[Examinetics$Work Order Header] woh
	inner join dbo.uv_WO_Status s on s.WO_No = woh.No_
where year(s.Service_Date) = 2021
	and s.WO_Status not in ('LOST', 'CANCELLED', 'VERBAL', 'OPEN', 'REQUESTED')




IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_ContactIDs'))
DROP TABLE #TBL_ContactIDs;

CREATE TABLE #TBL_ContactIDs
(
	ID			INT IDENTITY(1,1)
	, ContactID	VARCHAR(20)
	, OrgLevel	INT
)

DECLARE @ChildID		VARCHAR(20)
DECLARE @ParentID		VARCHAR(20)
DECLARE @OrgLevels		INT
DECLARE @StopIteration	BIT

--Build the parent table
SET @StopIteration = 0
SET @ChildID = (SELECT TOP 1 [Customer No_] FROM dbo.[Examinetics$Work Order Customers]	WHERE [Work Order No_] = @PARM_WO)

IF @ChildID IS NOT NULL
BEGIN
	WHILE @StopIteration <> 1
	BEGIN
		SET @ParentID = (SELECT TOP (1) CASE WHEN [Facility No_] <> '' THEN [Facility No_] ELSE [Company No_] END AS parent_number FROM dbo.Examinetics$Contact	WHERE No_ = @ChildID)
		INSERT INTO #TBL_ContactIDs
			VALUES (@ChildID, 0)
		IF @ParentID = @ChildID
			SET @StopIteration = 1
		SET @ChildID = @ParentID
	END
END

SET @OrgLevels = (SELECT COUNT(*) FROM #TBL_ContactIDs)

UPDATE #TBL_ContactIDs
SET OrgLevel = @OrgLevels - ID

--If the WO Header ReviewCustomerComments is not set, then delete and hierarchy records not directly related to the WO Customers.
DECLARE @ReviewCustomerComments TINYINT
SET @ReviewCustomerComments =	(SELECT TOP 1 [Review Customer Comments] FROM dbo.[Examinetics$Work Order Header] WHERE No_ = @PARM_WO)

IF @ReviewCustomerComments = 0
BEGIN
	DELETE #TBL_ContactIDs 
	WHERE ContactID NOT IN (SELECT [Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS AS ContactID	FROM dbo.[Examinetics$Work Order Customers]	WHERE [Work Order No_] = @PARM_WO) 
END

--Return the relevant comments.
SELECT	1			AS Sort
		, CON.No_	AS Customer_No
		, CON.Name AS Customer_Name
		, C.[Role]
		, C.Comment
		, NULLIF(C.Date, '1/1/1753') AS Dte 
		, C.Creator
		, C.Format
FROM dbo.[Examinetics$Comment Line] C
	INNER JOIN #TBL_ContactIDs T ON T.ContactID = C.No_ COLLATE Latin1_General_100_CI_AS
	INNER JOIN dbo.Examinetics$Contact CON ON CON.No_= T.ContactID COLLATE Latin1_General_100_CI_AS
WHERE CON.Inactive = 0 
	AND C.Inactive = 0
	AND LTRIM(RTRIM(Comment)) <> ''
	AND C.[Role] IN ('ALL', 'AUDIO_DP', 'DATA_SERVICES', 'DP_COORDINATOR', 'MMP_DP')

UNION ALL
SELECT	2			AS Sort
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, WOC.Code		AS Role
		, WOC.Comment	AS Comment
		, NULLIF(WOC.Date, '1/1/1753') AS Dte 
		, WOC.Creator
		, WOC.Format
FROM dbo.[Examinetics$Work Order Comment] WOC
	INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = WOC.[Document No_]
WHERE WOH.No_ = @PARM_WO
	AND WOC.Inactive = 0
	AND WOC.Code IN ('ALL', 'AUDIO_DP', 'DATA_SERVICES', 'DP_COORDINATOR', 'MMP_DP')

ORDER BY Sort
		, Role
		, Dte DESC
