DECLARE @PARM_CLIENTID	VARCHAR(12)
SET @PARM_CLIENTID = '110619'

SELECT	DISTINCT ORG.COMPANY AS ORG_ID
		, ORG.COMPANY_NAME AS ORG_NAME
		, U.UserName
		, U.UserId
		, EM.FirstName
		, R.RoleName
		, RG.GROUPNAME
		, U.LastActivityDate
FROM dbo.EXM_ORGINFO ORG
	INNER JOIN XMReportPortal_PROD.dbo.UserOrgAccess OA ON OA.ORGID = ORG.ORG_ID
	INNER JOIN XMReportPortal_PROD.dbo.aspnet_Users U ON U.UserID = OA.UserID
	INNER JOIN XMReportPortal_PROD.dbo.ExtMembership EM ON EM.UserID = U.UserID
	INNER JOIN XMReportPortal_PROD.dbo.aspnet_UsersInRoles UR ON UR.UserID = U.UserID
	INNER JOIN XMReportPortal_PROD.dbo.aspnet_Roles R ON R.RoleID = UR.RoleID
	LEFT OUTER JOIN XMReportPortal_PROD.dbo.UserReportGroupAccess UG ON UG.UserID = U.UserID
	LEFT OUTER JOIN XMReportPortal_PROD.dbo.ReportGroups RG ON RG.GroupID = UG.GroupID
WHERE R.ROLENAME <> 'Administrator' 
	AND U.UserName NOT LIKE '%@examinetics.com'
	AND (ORG.COMPANY = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
ORDER BY ORG.COMPANY_NAME
		, U.UserName



