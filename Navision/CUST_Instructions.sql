DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_SOURCE		INT
DECLARE @PARM_ROLE			VARCHAR(20)

SET @PARM_FACILITYID = '223936'
SET @PARM_SOURCE = 3
SET @PARM_ROLE = 'ALL'

SELECT	Company_No
		, Parent_No
		, Customer_No
		, Customer_Name
		, COMM.No_ AS Comm_No
		, COMM.Role
		, COMM.[Group]
		, COMM.Comment
		, NAV_reports.dbo.NAV_DateStr(COMM.Date, 1) AS Date
		, COMM.Creator
		, COMM.Format
		, COMM.Inactive
FROM
(
	SELECT	COMP.[Company No_] AS Company_No
			, P.Parent_No
			, CUS.No_ AS Customer_No
			, CUS.Name AS Customer_Name
    FROM dbo.Examinetics$Customer CUS
		INNER JOIN dbo.Examinetics$Contact COMP ON COMP.No_ = CUS.No_
		LEFT OUTER JOIN
			(
				SELECT	NO_ AS Customer_No
						, [Facility No_] AS Parent_No
				FROM dbo.Examinetics$Contact
			) P ON P.Customer_No = CUS.No_
				AND Parent_No <> CUS.No_
				AND Parent_No <> ''
	WHERE CUS.No_ = @PARM_FACILITYID 
) C
	INNER JOIN dbo.[Examinetics$Comment Line] COMM ON (COMM.No_ = C.Customer_No AND @PARM_SOURCE >= 1
														OR (COMM.No_ = C.Parent_No AND @PARM_SOURCE >= 2)
														OR (COMM.No_ = C.Company_No AND @PARM_SOURCE >= 3))
													AND COMM.[Table Name] = 1
													AND COMM.Inactive = 0
													AND COMM.Role IN (@PARM_ROLE)

SELECT DISTINCT Role
FROM dbo.[Examinetics$Comment Line]
WHERE No_ = @PARM_FACILITYID
	AND [Table Name] = 1
	AND Inactive = 0
ORDER BY Role
