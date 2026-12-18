CREATE PROCEDURE [dbo].[up_EXM_SaluxDailyReturnEmails]
AS
BEGIN

/*==========================|====================================================================================================================================
	Object Name:            up_EXM_SaluxDailyReturnEmails
	Developer:              RKF
	Date:					6/20/2023
	Functional Overview:    Provide a daily email to Salux users reminding them to about the return of their Salux unit
============================|====================================================================================================================================*/

DECLARE @var_WOStartDate	DATETIME
DECLARE @VAR_Email1			VARCHAR(MAX)
DECLARE @VAR_Email2			VARCHAR(MAX)
DECLARE @VAR_Email3			VARCHAR(MAX)
DECLARE @VAR_Email4			VARCHAR(MAX)

DECLARE @VAR_Company_No					VARCHAR(30)
DECLARE	@VAR_Company_Name				VARCHAR(50)
DECLARE @VAR_Customer_No				VARCHAR(30)
DECLARE @VAR_Customer_Name				VARCHAR(50)
DECLARE @VAR_WO_No						VARCHAR(20)
DECLARE @VAR_Service_End_Date			VARCHAR(10)
DECLARE @VAR_ProgramToContactName		VARCHAR(50)
DECLARE @VAR_ProgramToContactFirstName	VARCHAR(30)
DECLARE @VAR_ContactEmail				VARCHAR(256)
DECLARE @VAR_EmailTrigger				INT

DECLARE @bccRecipients	VARCHAR(256)
DECLARE @bodyContent	VARCHAR(MAX)
DECLARE @emailSubject	VARCHAR(800)

SET @var_WOStartDate = '6/19/2023'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_SALES'))
DROP TABLE #TBL_SALES;

CREATE TABLE #TBL_SALES
(
	Sales_Manager			VARCHAR(20)
	, DisplayName			VARCHAR(100)
	, SalesTitle			VARCHAR(256)
	, OfficePhone			VARCHAR(20)
	, MobilePhone			VARCHAR(20)
	, Sales_ManagerEmail	VARCHAR(256)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_EmailCandidates'))
DROP TABLE #TBL_EmailCandidates;

CREATE TABLE #TBL_EmailCandidates
(
	Company_No					VARCHAR(30)
	, Company_Name				VARCHAR(50)
	, Customer_No				VARCHAR(30)
	, Customer_Name				VARCHAR(50)
	, OnDemand_Tier				VARCHAR(20)
	, WO_No						VARCHAR(20)
	, Service_Start_Date		DATETIME
	, Service_End_Date			DATETIME
	, Sales_Manager				VARCHAR(20)
	, Sales_ManagerEmail		VARCHAR(256)
	, ProgramToContactName		VARCHAR(50)
	, ProgramToContactFirstName	VARCHAR(30)
	, ContactEmail				VARCHAR(256)
	, Tests_Received			INT
	, EmailTrigger				INT
	, EmailTriggerVerbiage		VARCHAR(100)
)

INSERT INTO #TBL_SALES
	VALUES	('JOCONNOR', 'Jason O''Connor', 'National Sales Manager', '913.748.2078', '913.424.5333', 'joconnor@examinetics.com')
			, ('KCHICK', 'Kim Chick', 'Commercial Excellence and West Coast Manager', '913.323.2454', '469.438.3920', 'kim.chick@examinetics.com')
			, ('JPRICHARD', 'Jason Prichard', 'Regional Sales Manager', '913.323.2429', '913.323.2429', 'jason.prichard@examinetics.com')
			, ('CDOERSTE', 'Clay Doerste', 'Regional Sales Manager', '913.748.2098', '913.205.4144', 'clay.doerste@examinetics.com')
			, ('SGAY', 'Stephen Gay', 'National Sales Manager', '913.748.2055', '267.210.4362', 'stephen.gay@examinetics.com')

INSERT INTO #TBL_EmailCandidates
	SELECT	Company_No
			, Company_Name
			, Customer_No
			, Customer_Name
			, OnDemand_Tier
			, WO_No
			, Service_Start_Date
			, Service_End_Date
			, Sales_Manager
			, Sales_ManagerEmail
			, ProgramToContactName
			, ProgramToContactFirstName
			, CASE	WHEN EmailTrigger = 4
					THEN Sales_ManagerEmail COLLATE Latin1_General_100_CI_AS 
					ELSE ProgramToContactEmail END AS ContactEmail
			, Tests_Received
			, EmailTrigger
			, CASE EmailTrigger
				WHEN 1 THEN '7 Days After Rental Work Order Start Date AND Has Tests'
				WHEN 2 THEN '7 Days After Rental Work Order Start Date AND Has NO Tests'
				WHEN 3 THEN 'On Rental Work Order End Date AND Not Received'
				WHEN 4 THEN '7 Days After Rental Work Order End Date AND Not Received' END EmailTriggerVerbiage
	FROM
	(
		SELECT	WO.Company_No
				, WO.Company_Name
				, WO.Customer_No
				, WO.Customer_Name
				, WO.OnDemand_Tier
				, WO.WO_No
				, WO.Service_Start_Date
				, WO.Service_End_Date
				, WO.Sales_Manager
				, S.Sales_ManagerEmail
				, WO.ProgramToContactName
				, CASE	WHEN CHARINDEX(' ', WO.ProgramToContactName) = 0 
						THEN WO.ProgramToContactName 
						ELSE LEFT(WO.ProgramToContactName, CHARINDEX(' ', WO.ProgramToContactName) - 1) END AS ProgramToContactFirstName
				, WO.ProgramToContactEmail
				, WO.Tests_Received
				, CASE WHEN DATEDIFF(DAY, WO.Service_Start_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) = 7 AND WO.Tests_Received > 0 THEN 1
						WHEN DATEDIFF(DAY, WO.Service_Start_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) = 7 AND WO.Tests_Received = 0 THEN 2
						WHEN WO.Service_End_Date = CONVERT(DATETIME, CONVERT(DATE, GETDATE())) THEN 3
						WHEN DATEADD(DAY, 7, WO.Service_End_Date) <=  CONVERT(DATETIME, CONVERT(DATE, GETDATE())) THEN 4
						END AS EmailTrigger
		FROM EXM_NAVISION.dbo.uv_OnDemand_WO_Header WO
			INNER JOIN #TBL_SALES S ON S.Sales_Manager = WO.Sales_Manager COLLATE Latin1_General_100_CI_AS
		WHERE Date_Shipped_Flag = 1
			AND Date_Returned_Flag = 0
			AND OnDemand_Tier = 'TIER 6'
			AND Service_Start_Date >= @var_WOStartDate
	) X
	WHERE EmailTrigger IS NOT NULL

--SELECT * FROM #TBL_EmailCandidates
	--========================================================================================================================================
	-- Start Emailing Process
	--========================================================================================================================================
	DECLARE Cursor_EMAIL cursor FOR
		SELECT	Company_No
				, Company_Name
				, Customer_No
				, Customer_Name
				, WO_No
				, CONVERT(VARCHAR(10), Service_End_Date, 101) AS Service_End_Date
				, ProgramToContactName
				, ProgramToContactFirstName
				, ContactEmail
				, EmailTrigger
		FROM #TBL_EmailCandidates
		ORDER BY EmailTrigger

		OPEN Cursor_EMAIL
		FETCH NEXT
		FROM Cursor_EMAIL
		INTO @VAR_Company_No
			, @VAR_Company_Name
			, @VAR_Customer_No
			, @VAR_Customer_Name
			, @VAR_WO_No
			, @VAR_Service_End_Date
			, @VAR_ProgramToContactName
			, @VAR_ProgramToContactFirstName
			, @VAR_ContactEmail
			, @VAR_EmailTrigger

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			IF @VAR_EmailTrigger = 1
			BEGIN
				SET @emailSubject = 'Salux Rental – You’re At The Halfway Point'
				SET @bodyContent = '<html><head><style>body {font-family: Calibri;	font-size: 16px;}</style></head>'
									+ '<body><table style="width:640px;"><tr><td>'
									+ '<p>Hi ' + @VAR_ProgramToContactFirstName + ',</p>'
									+ '<p>We hope that Salux has been a positive addition to your hearing conservation program, and you are seeing the benefits of the most convenient way to perform hearing testing.</p>'
									+ '<p>This is a reminder that you are halfway through the 14-day rental period.</p>'
									+ '<p>In the next week you should finish your testing, perform any retests you need, and plan to ship Salux back to Examinetics.</p>'
									+ '<p>Please reach out to the Salux Support team if you have any questions or need help to complete your testing experience.</p>'
									+ '<p>Sincerely,</p>'					
									+ '<span style="font-family:Calibri,serif;font-size:18px;color:#222c7d";><b>The Salux Support Team</b></span><br>'
									+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;">Phone: 844-Go-Salux<br>'
									+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="mailto:salux@examinetics.com">Salux Support Email</b></span>'
									+ '</td></tr></table></body></html>'
			END
			ELSE
			IF @VAR_EmailTrigger = 2
			BEGIN
				SET @emailSubject = 'Salux Rental – You’re At The Halfway Point'
				SET @bodyContent = '<html><head><style>body {font-family: Calibri;	font-size: 16px;}</style></head>'
									+ '<body><table style="width:640px;"><tr><td>'
									+ '<p>Hi ' + @VAR_ProgramToContactFirstName + ',</p>'
									+ '<p>This is a reminder that you are halfway through the 14-day rental period.</p>'
									+ '<p>It does not appear that you have performed any tests yet. You still have another week to perform your testing, conduct any retests you need, and ship Salux back to Examinetics.</p>'
									+ '<p>Please reach out to the Salux Support team if you have any questions or need help to complete your testing experience. If you need extra time to complete your testing, please reach out to us to request an extension of your rental period.</p>'
									+ '<p>We hope that Salux will be a positive addition to your hearing conservation program, and you see the benefits of the most convenient way to perform hearing testing.</p>'
									+ '<p>Sincerely,</p>'
									+ '<span style="font-family:Calibri,serif;font-size:18px;color:#222c7d";><b>The Salux Support Team</b></span><br>'
									+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;">Phone: 844-Go-Salux<br>'
									+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="mailto:salux@examinetics.com">Salux Support Email</b></span>'
									+ '</td></tr></table></body></html>'
			END
			ELSE
			IF @VAR_EmailTrigger = 3
			BEGIN
				SET @emailSubject = 'Salux Rental – Your Rental Period Is Over'
				SET @bodyContent = '<html><head><style>body {font-family: Calibri;	font-size: 16px;}</style></head>'
									+ '<body><table style="width:640px;"><tr><td>'
									+ '<p>Hi ' + @VAR_ProgramToContactFirstName + ',</p>'
									+ '<p>We hope that Salux will be a positive addition to your hearing conservation program, and you see the benefits of the most convenient way to perform hearing testing.</p>'
									+ '<p>Your 14-day rental period is now over. If you have already sent your Salux kit back to Examinetics, you can ignore this email.</p>'
									+ '<p>If you have not shipped your kit back to us, it is now time to put it in the mail. Please reach out to us if you need to discuss shipping arrangements or an extension of your rental period to complete testing. Our support team is happy to discuss plans with you if you need more time.</p>'
									+ '<p>There is a <b>$100/day late fee</b> if the kit is not mailed by the end of the rental period agreement date.</p>'
									+ '<p>We appreciate you choosing Examinetics to be your partner in hearing conservation.</p>'
									+ '<p>Sincerely,</p>'
									+ '<span style="font-family:Calibri,serif;font-size:18px;color:#222c7d";><b>The Salux Support Team</b></span><br>'
									+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;">Phone: 844-Go-Salux<br>'
									+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="mailto:salux@examinetics.com">Salux Support Email</b></span>'
									+ '</td></tr></table></body></html>'
			END
			ELSE
			IF @VAR_EmailTrigger = 4
			BEGIN
				SET @emailSubject = 'Salux Rental – Client Kit Is Overdue'
				SET @bodyContent = '<html><head><style>body {font-family: Calibri;	font-size: 16px;}</style></head>'
									+ '<body><table style="width:640px;"><tr><td>'
									+ '<p>Work Order: <span style="font-family:Calibri,serif;font-size:16px;color:#FF0000;"><b>' + @VAR_WO_No + '</b></span></p>'
									+ '<p>Company:  <span style="font-family:Calibri,serif;font-size:16px;color:#FF0000;"><b>' + @VAR_Company_Name + ' (' + @VAR_Company_No + ')</b></span></p>'
									+ '<p>Customer:  <span style="font-family:Calibri,serif;font-size:16px;color:#FF0000;"><b>' + @VAR_Customer_Name + ' (' + @VAR_Customer_No + ')</b></span></p>'
									+ '<p>Program Contact Name:  <span style="font-family:Calibri,serif;font-size:16px;color:#FF0000;"><b>' + @VAR_ProgramToContactName + '</b></span></p>'
									+ '<p>Service End Date:  <span style="font-family:Calibri,serif;font-size:16px;color:#FF0000;"><b>' + @VAR_Service_End_Date + '</b></span></p>'
									+ '<p>This is an alert that the above client is overdue on their Salux rental return.</p>'
									+ '<p>Please contact Megan Morford to discuss collection and late fees.</p>'
									+ '</td></tr></table></body></html>'
			END

			SET @bccRecipients = 'randy.frain@examinetics.com'

			EXEC msdb.dbo.sp_send_dbmail @profile_name				= 'SaluxOnDemand'
										, @subject					= @emailSubject
										--, @recipients				= 'chad.coleman@examinetics.com'
										, @recipients				= @VAR_ContactEmail
										, @body_format				= 'html'
										, @body						= @bodyContent
										, @blind_copy_recipients	= @bccRecipients

			-- fetch next record
			FETCH NEXT
			FROM Cursor_EMAIL
			INTO @VAR_Company_No
				, @VAR_Company_Name
				, @VAR_Customer_No
				, @VAR_Customer_Name
				, @VAR_WO_No
				, @VAR_Service_End_Date
				, @VAR_ProgramToContactName
				, @VAR_ProgramToContactFirstName
				, @VAR_ContactEmail
				, @VAR_EmailTrigger
		END

	-- Release cursor
	CLOSE Cursor_EMAIL
	DEALLOCATE Cursor_EMAIL
END
GO


