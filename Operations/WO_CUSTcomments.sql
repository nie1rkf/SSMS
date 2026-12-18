--select * from dbo.[Examinetics$Comment Line] where No_ = '112151'

declare @PARM_WO	varchar(20)
declare @PARM_Role	varchar(20)

set @PARM_WO = '766741'
set @PARM_Role = 'ALL'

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
SELECT	T.OrgLevel AS OrgLevel
		, CON.Contract_Parent AS ContractParent
		, T.ContactID AS ContactID
		, CON.Name AS ContactName
		, C.Inactive     
		, C.[Role]
		, C.[Group] 
		, C.Comment
		, NULLIF(CONVERT(VARCHAR(10), C.Date, 101), '1/1/1753') AS Date 
		, REPLACE(C.Creator, 'TPA\', '') AS Creator
		, C.Format
FROM dbo.[Examinetics$Comment Line] C
	INNER JOIN #TBL_ContactIDs T ON T.ContactID = C.No_ COLLATE Latin1_General_100_CI_AS
	INNER JOIN dbo.Examinetics$Contact CON ON CON.No_= T.ContactID COLLATE Latin1_General_100_CI_AS
WHERE CON.Inactive = 0 
	AND C.Inactive = 0
	AND LTRIM(RTRIM(Comment)) <> ''
	AND (('OHS' IN (@PARM_Role) AND [Role] IN ('ALL', 'OHS', 'SSER', 'DATA_PROCESSING')) OR [Role] IN (@PARM_Role) OR 'ALL' IN (@PARM_Role))
ORDER BY C.[Role]
		, NULLIF(C.Date, '1/1/1753') DESC
		, C.Comment
--SELECT DISTINCT REPLACE([Role], 'ALL', '') AS [Role]
--		, REPLACE([Role], 'ALL', ' ALL') AS Role_Label
--FROM dbo.[Examinetics$Comment Line]
--WHERE Role <> ''
--ORDER BY [Role]

--SELECT * FROM dbo.[Examinetics$Comment Line]
-- WHERE Role = 'ALL'
-- AND Inactive = 0


select * from dbo.[Examinetics$Comment Line]
where Creator like '%tami%'