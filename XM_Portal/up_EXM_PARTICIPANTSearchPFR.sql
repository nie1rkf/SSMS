USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_PARTICIPANTSearchPFR]    Script Date: 1/6/2022 5:59:41 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ===========================================================
-- Author:		Randy Frain
-- Create date: 01/6/2022
-- Description:	Gets Participants for the Person Find Control 
-- on the XM Report Portal
-- ===========================================================
CREATE PROCEDURE [dbo].[up_EXM_PARTICIPANTSearchPFR]
	-- Add the parameters for the stored procedure here
	@PARM_ClientID			varchar(12),					-- ORG2_ID of participant
	@PARM_FacilityID		varchar(12) = NULL,				-- ORG9_ID of participant
	@PARM_FirstName			varchar(30) = NULL,				-- first name
	@PARM_LastName			varchar(30) = NULL,				-- last name
	@PARM_InternalID		varchar(25) = NULL,				-- XID
	@PARM_EmployerID		varchar(25) = NULL,				-- EID
	@PARM_GovtID			varchar(25) = NULL,				-- Government ID (Social)
	@PARM_DOB				datetime	= NULL,				-- Birth Date
	@PARM_IgnoreZeros		bit			= NULL				-- Ignore leading zeros for second id
AS
BEGIN
	SET NOCOUNT ON;

	IF ISNULL(@PARM_InternalID, '') <> ''
	BEGIN	
		SELECT ORG2_ID, ORG9_ID, EMPLOYEE_ID, SECOND_ID, FIRST_NAME, LAST_NAME, BIRTH_DATE, SOCIAL_ID
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = @PARM_CLIENTID 
			AND (ISNULL(@PARM_FACILITYID, '') = '' OR ORG9_ID = @PARM_FACILITYID)
			AND EMPLOYEE_ID = @PARM_INTERNALID
	END
	ELSE 
	BEGIN
		SELECT ORG2_ID, ORG9_ID, EMPLOYEE_ID, SECOND_ID, FIRST_NAME, LAST_NAME, BIRTH_DATE, SOCIAL_ID
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = @PARM_CLIENTID
			AND (ISNULL(@PARM_FACILITYID, '') = '' OR ORG9_ID = @PARM_FACILITYID)
			AND (ISNULL(@PARM_INTERNALID, '') = '' OR EMPLOYEE_ID = @PARM_INTERNALID)
			AND (ISNULL(@PARM_FIRSTNAME, '') = '' OR FIRST_NAME LIKE @PARM_FIRSTNAME + '%')
			AND (ISNULL(@PARM_LASTNAME, '') = '' OR LAST_NAME LIKE @PARM_LASTNAME + '%')
			AND (ISNULL(@PARM_GOVTID, '') = '' OR SOCIAL_ID = @PARM_GOVTID)
			AND (@PARM_DOB IS NULL OR BIRTH_DATE = @PARM_DOB)
			AND (ISNULL(@PARM_EMPLOYERID, '') = '' OR CHARINDEX(@PARM_EMPLOYERID, SECOND_ID) > 0)
	END
END




GO


