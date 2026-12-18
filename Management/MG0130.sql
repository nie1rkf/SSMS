
DECLARE @PARM_YR		INT
DECLARE @PARM_CAPTURE		INT
DECLARE @PARM_AUDIO_MODEL	INT

SET @PARM_YR			= 2026
--SET @PARM_CAPTURE		= 3
--SET @PARM_AUDIO_MODEL	= 1


SELECT	UserId
		, FirstName
		, UserName
		, ORG2_ID
		, ORG2_NAME
		, IsApproved
		, CAPTURE_SORT
		, CAPTURE_ITEM
		, RESULT
		, CASE WHEN CAPTURE_SORT = 3 THEN [Audiometer Model] ELSE '' END AS [Audiometer Model]
		, LastActivityDate
FROM
(
	SELECT	[UserId]
			, [FirstName]
			, [UserName]
			, ORG2_ID
			, ORG2_NAME
			, [IsApproved]
			, CASE WHEN CAPTURE_ITEM	= 'Medical'						THEN 1
				WHEN CAPTURE_ITEM		= 'Audio Entry'					THEN 2
				WHEN CAPTURE_ITEM		= 'Audiometer Entry'			THEN 3
				WHEN CAPTURE_ITEM		= 'Audio Edit'					THEN 4
				WHEN CAPTURE_ITEM		= 'Incident Tracking'			THEN 5
				WHEN CAPTURE_ITEM		= 'Fit Test Entry'				THEN 6
				WHEN CAPTURE_ITEM		= 'Demographic Editing'			THEN 7
				WHEN CAPTURE_ITEM		= 'Has Corp Clearance'			THEN 8
				WHEN CAPTURE_ITEM		= 'View All Clients'			THEN 9
				WHEN CAPTURE_ITEM		= 'View Inactive Facilities'	THEN 10 END AS CAPTURE_SORT
			, CAPTURE_ITEM
			, RESULT
			, [Audiometer Model]
			, [LastActivityDate]
	FROM
	(
		SELECT	DISTINCT U.[UserId]
				, EXM.[FirstName]
				, U.[UserName]
				, ORG.[OrgID] AS ORG2_ID
				, O2.ORG_NAME AS ORG2_NAME
				, M.[IsApproved]
				, CONVERT(VARCHAR(50), EXM.[IsMedical])						AS 'Medical'
				, CONVERT(VARCHAR(50), EXM.[IsAllowedAudioEntry])			AS 'Audio Entry'
				, CONVERT(VARCHAR(50), EXM.[IsAllowedAudiometerEntry])		AS 'Audiometer Entry'
				, CONVERT(VARCHAR(50), EXM.[IsAllowedTestEdit])				AS 'Audio Edit'
				, CONVERT(VARCHAR(50), EXM.[IsAllowedIncidentTracking])		AS 'Incident Tracking'
				, CONVERT(VARCHAR(50), EXM.[IsAllowedFitTest])				AS 'Fit Test Entry'
				, CONVERT(VARCHAR(50), EXM.[IsAllowedDemoEdit])				AS 'Demographic Editing'
				, CONVERT(VARCHAR(50), EXM.[HasClearnace])					AS 'Has Corp Clearance'
				, CONVERT(VARCHAR(50), EXM.[CanViewAllClients])				AS 'View All Clients'
				, CONVERT(VARCHAR(50), EXM.[ViewInactiveFacilities])		AS 'View Inactive Facilities'
				, EXM.[AudiometerType]										AS 'Audiometer Model'
				, U.[LastActivityDate]
		 FROM [XMReportPortal_PROD].[dbo].[aspnet_Users] U
			INNER JOIN [XMReportPortal_PROD].[dbo].[UserOrgAccess] ORG ON ORG.[UserId] = U.[UserId]
			INNER JOIN [dbo].[EXM_ORGINFO] O2 ON O2.ORG_ID = ORG.[OrgID]
											AND O2.ORG_NUM = 2
			INNER JOIN [XMReportPortal_PROD].[dbo].[aspnet_UsersInRoles] UIR ON UIR.[UserId] = U.[UserId]
			INNER JOIN [XMReportPortal_PROD].[dbo].[aspnet_Roles] R ON R.[RoleId] = UIR.[RoleId]
			INNER JOIN [XMReportPortal_PROD].[dbo].[aspnet_Membership] M ON M.[UserId] = U.[UserId]
			INNER JOIN [XMReportPortal_PROD].[dbo].[ExtMembership] EXM ON EXM.[UserId] = U.[UserId]
		WHERE R.[RoleName] NOT IN ('Administrator')

	) T
	UNPIVOT
	(
		RESULT FOR CAPTURE_ITEM IN 
				([Medical]
				 , [Audio Entry]
				 , [Audiometer Entry]
				 , [Audio Edit]
				 , [Incident Tracking]
				 , [Fit Test Entry]
				 , [Demographic Editing]
				 , [Has Corp Clearance]
				 , [View All Clients]
				 , [View Inactive Facilities])
	) X
) F
WHERE YEAR([LastActivityDate]) = @PARM_YR
	--AND RESULT = 1
	--AND CAPTURE_SORT IN (@PARM_CAPTURE)
	--AND ((@PARM_AUDIO_MODEL = 1 AND [Audiometer Model] IS NOT NULL)
	--	OR @PARM_AUDIO_MODEL = 0)
ORDER BY UserName