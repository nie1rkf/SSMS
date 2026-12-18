/*
SELECT TOP (1000) [ApplicationId]
      ,[UserId]
      ,[UserName]
      ,[LoweredUserName]
      ,[MobileAlias]
      ,[IsAnonymous]
      ,[LastActivityDate]
  FROM [XMReportPortal_PROD].[dbo].[aspnet_Users]
  where [UserName] = 'brewch@amazon.com'

SELECT TOP (1000) [ApplicationId]
      ,[UserId]
      ,[Password]
      ,[PasswordFormat]
      ,[PasswordSalt]
      ,[MobilePIN]
      ,[Email]
      ,[LoweredEmail]
      ,[PasswordQuestion]
      ,[PasswordAnswer]
      ,[IsApproved]
      ,[IsLockedOut]
      ,[CreateDate]
      ,[LastLoginDate]
      ,[LastPasswordChangedDate]
      ,[LastLockoutDate]
      ,[FailedPasswordAttemptCount]
      ,[FailedPasswordAttemptWindowStart]
      ,[FailedPasswordAnswerAttemptCount]
      ,[FailedPasswordAnswerAttemptWindowStart]
      ,[Comment]
  FROM [XMReportPortal_PROD].[dbo].[aspnet_Membership]
  where [UserId] = '52548A0F-DB96-4975-A5C5-53EEF5A2976A'

SELECT TOP (1000) [UserId]
      ,[RoleId]
  FROM [XMReportPortal_PROD].[dbo].[aspnet_UsersInRoles]
  where [UserId] = '52548A0F-DB96-4975-A5C5-53EEF5A2976A'

  SELECT TOP (1000) [OrgID]
      ,[UserID]
  FROM [XMReportPortal_PROD].[dbo].[UserOrgAccess]
    where [UserId] = '52548A0F-DB96-4975-A5C5-53EEF5A2976A'

SELECT TOP (1000) [UserID]
      ,[FirstName]
      ,[CreatedBy]
      ,[IsMedical]
      ,[DisclaimerViewComplete]
      ,[DisclaimerViewedDate]
      ,[FirstSecurityQuestionChanged]
      ,[PasswordChanged]
      ,[LastClientSelected]
      ,[QuestAccess]
      ,[IsAllowedAudioEntry]
      ,[ViewInactiveFacilities]
      ,[CanViewAllClients]
      ,[HasClearnace]
      ,[AudiometerType]
      ,[IsAllowedTestEdit]
      ,[AllowNoFacilityTest]
      ,[LastLoginDate]
      ,[LastLoginDateHold]
      ,[IsAllowedFitTest]
      ,[IsAllowedDemoEdit]
      ,[IsAllowedIncidentTracking]
      ,[IsAllowedAudiometerEntry]
      ,[SecurityQuestionAttempts]
      ,[PasswordResetToken]
      ,[PasswordResetExpire]
      ,[IsAllowedAudiometerFileImport]
      ,[FileImportAudiometerID]
      ,[FileImportAudiometerPath]
  FROM [XMReportPortal_PROD].[dbo].[ExtMembership]
    where [UserId] = '52548A0F-DB96-4975-A5C5-53EEF5A2976A'

	SELECT TOP (1000) [ApplicationId]
      ,[UserId]
      ,[UserName]
      ,[LoweredUserName]
      ,[MobileAlias]
      ,[IsAnonymous]
      ,[LastActivityDate]
  FROM [XMReportPortal_PROD].[dbo].[aspnet_Users]
  where [UserName] = 'randy.frain@examinetics.com'
*/
DECLARE @Email NVARCHAR(256)
DECLARE @ORG9_ID	VARCHAR(12)
DECLARE @UserId NVARCHAR(256)
DECLARE @FirstName	VARCHAR(50)

set @Email = 'climark@amazon.com' SET @ORG9_ID = '305663' SET @FirstName = 'Mark'

insert into [XMReportPortal_PROD].[dbo].[aspnet_Users](ApplicationId, UserName, LoweredUserName, MobileAlias, IsAnonymous, LastActivityDate)
values ('C8D0984C-2132-4729-8106-8ECE8474420D', @Email, @Email, NULL, 0, GETDATE())

SELECT @UserId = [UserId] 
FROM [XMReportPortal_PROD].[dbo].[aspnet_Users] where [UserName] = @Email

INSERT INTO [XMReportPortal_PROD].[dbo].[aspnet_Membership]([ApplicationId], [UserId], [Password], [PasswordFormat], [PasswordSalt], [MobilePIN], [Email], [LoweredEmail], [PasswordQuestion], [PasswordAnswer], [IsApproved], [IsLockedOut], [CreateDate], [LastLoginDate], [LastPasswordChangedDate], [LastLockoutDate], [FailedPasswordAttemptCount], [FailedPasswordAttemptWindowStart], [FailedPasswordAnswerAttemptCount], [FailedPasswordAnswerAttemptWindowStart], [Comment])
SELECT [ApplicationId], @UserId, [Password], [PasswordFormat], [PasswordSalt], [MobilePIN], @Email, @Email, [PasswordQuestion], [PasswordAnswer], [IsApproved], [IsLockedOut], [CreateDate], [LastLoginDate], [LastPasswordChangedDate], [LastLockoutDate], [FailedPasswordAttemptCount], [FailedPasswordAttemptWindowStart], [FailedPasswordAnswerAttemptCount], [FailedPasswordAnswerAttemptWindowStart], [Comment]
FROM [XMReportPortal_PROD].[dbo].[aspnet_Membership] where [UserId] = '52548A0F-DB96-4975-A5C5-53EEF5A2976A'

insert into  [XMReportPortal_PROD].[dbo].[aspnet_UsersInRoles](UserId, RoleId)
SELECT @UserId, [RoleId]
FROM [XMReportPortal_PROD].[dbo].[aspnet_UsersInRoles] where [UserId] = '52548A0F-DB96-4975-A5C5-53EEF5A2976A'

insert into  [XMReportPortal_PROD].[dbo].[UserOrgAccess] ([OrgID], [UserID])
SELECT @ORG9_ID, @UserId FROM [XMReportPortal_PROD].[dbo].[UserOrgAccess] where [UserId] = '52548A0F-DB96-4975-A5C5-53EEF5A2976A'

INSERT INTO [XMReportPortal_PROD].[dbo].[ExtMembership] ([UserID], [FirstName], [CreatedBy], [IsMedical], [DisclaimerViewComplete], [DisclaimerViewedDate], [FirstSecurityQuestionChanged], [PasswordChanged], [LastClientSelected], [QuestAccess], [IsAllowedAudioEntry], [ViewInactiveFacilities], [CanViewAllClients], [HasClearnace], [AudiometerType], [IsAllowedTestEdit], [AllowNoFacilityTest], [LastLoginDate], [LastLoginDateHold], [IsAllowedFitTest], [IsAllowedDemoEdit], [IsAllowedIncidentTracking], [IsAllowedAudiometerEntry], [SecurityQuestionAttempts], [PasswordResetToken], [PasswordResetExpire], [IsAllowedAudiometerFileImport], [FileImportAudiometerID], [FileImportAudiometerPath])
SELECT @UserId, @FirstName, 'B94F9FA0-364D-42A2-B033-2A87EC579FAC', [IsMedical], [DisclaimerViewComplete], [DisclaimerViewedDate], [FirstSecurityQuestionChanged], [PasswordChanged], [LastClientSelected], [QuestAccess], [IsAllowedAudioEntry], [ViewInactiveFacilities], [CanViewAllClients], [HasClearnace], [AudiometerType], [IsAllowedTestEdit], [AllowNoFacilityTest], [LastLoginDate], [LastLoginDateHold], [IsAllowedFitTest], [IsAllowedDemoEdit], [IsAllowedIncidentTracking], [IsAllowedAudiometerEntry], [SecurityQuestionAttempts], [PasswordResetToken], [PasswordResetExpire], [IsAllowedAudiometerFileImport], [FileImportAudiometerID], [FileImportAudiometerPath]
FROM [XMReportPortal_PROD].[dbo].[ExtMembership] where [UserId] = '52548A0F-DB96-4975-A5C5-53EEF5A2976A'

INSERT INTO [XMReportPortal_PROD].[dbo].[EXM2_ReportGroupUserAccess](ReportGroupID, UserID) 
	VALUES (1, @UserId), (2, @UserId), (3, @UserId)

INSERT INTO [XMReportPortal_PROD].[dbo].[EXM2_PermissionGroupUserAccess] ([PermissionGroupID], [UserID])
	VALUES (1, @UserId)

	select *
	from [XMReportPortal_PROD].[dbo].[aspnet_Users]
	where [UserID] in (
	select [UserID]
	from [XMReportPortal_PROD].[dbo].[UserOrgAccess] 
	where [OrgID] in ('326929', '326341'))