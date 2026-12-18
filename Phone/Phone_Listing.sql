DECLARE @PARM_Type VARCHAR(20)
DECLARE @PARM_Name VARCHAR(20)

SET @PARM_Type = 'all'
SET @PARM_Name = ''

SELECT PHONE_ASSIGNMENT AS LIST_NAME
		, EXT
		, COALESCE(LEFT(M.[Mobile Phone No_] ,12),'') AS MOBILE
		, F.FAX
		, [Active Directory ID] AS EMAIL
		, NUMBER_TYPE
		, len(PHONE_ASSIGNMENT) as len_ph_ass
		, len(EXT) as len_EXT
		, len(LEFT(M.[Mobile Phone No_] ,12)) as len_mobile
		,  len([Active Directory ID]) AS len_ad
		, len(NUMBER_TYPE) as len_number

FROM
	(
--		  Generate Phone Assignment Listing
		SELECT	CASE WHEN (COMMA_NAME > 0) 
					THEN FIRST_NAME + ' ' + LAST_NAME ELSE PHONE_DESCRIPTION END AS PHONE_ASSIGNMENT
				, PHONE_DESCRIPTION, EMP_ID, EXT, NUMBER_TYPE
		FROM
			(
				SELECT		Description AS PHONE_DESCRIPTION
							, NAV_Reports.dbo.NAV_EmployeeNO_Extension(device) AS EMP_ID
							, CASE WHEN (Device <='1610') THEN 'SERVICE'
								 WHEN (Device BETWEEN '1611' AND '2001') THEN 'FAX'
								 WHEN (Device BETWEEN '2002' AND '2120') THEN 'OFFICE'
								 WHEN (Device = '2121') THEN 'FAX'
								 WHEN (Device BETWEEN '2122' AND '2136') THEN 'OFFICE'
								 WHEN (Device = '2137') THEN 'FAX'
								 WHEN (Device BETWEEN '2138' AND '2145') THEN 'OFFICE'
								 WHEN (Device = '2155') THEN 'FAX'
								 WHEN (Device BETWEEN '2156' AND '2500') THEN 'OFFICE'
								 WHEN (Device BETWEEN '2501' AND '2700') THEN 'VMAIL'
								 WHEN (Device BETWEEN '2701' AND '2705') THEN 'OFFICE'
								 WHEN (Device BETWEEN '2706' AND '2709') THEN 'SERVICE'
								 WHEN (Device BETWEEN '2710' AND '2713') THEN 'OFFICE'
								 WHEN (Device BETWEEN '2714' AND '2800') THEN 'VMAIL'
								 WHEN (Device = '4357') THEN 'OFFICE'
								 WHEN (Device = '913-322-6038') THEN 'FAX'
								 ELSE 'SERVICE' END AS NUMBER_TYPE,
							CASE WHEN ISNUMERIC(RIGHT(Description, 4)) = 1 
								THEN RIGHT(Description, 4) ELSE Device END as EXT,
							CHARINDEX ( ',', Description) AS COMMA_NAME,
							CASE WHEN CHARINDEX ( ',', Description) > 0 THEN LEFT(Description, CHARINDEX ( ',', Description) -1) ELSE '' END AS LAST_NAME,
							CASE WHEN CHARINDEX ( ',', Description) > 0 THEN LTRIM(RIGHT(Description, LEN(Description) - CHARINDEX ( ',', Description))) ELSE '' END AS FIRST_NAME
				FROM		dbo.PhoneConfigurationDeviceList
			) AS LISTINGS
		WHERE NUMBER_TYPE <> 'SERVICE' 
	) AS PHONE_LISTING
	
	--Generate Office and VMAIL column
	LEFT OUTER JOIN 
		(
			SELECT		Description, DEVICE AS OFFICE_VMAIL
			FROM		dbo.PhoneConfigurationDeviceList
			WHERE (Device BETWEEN '2002' AND '2120')	--OFFICE
				OR (Device BETWEEN '2122' AND '2136')	--OFFICE
				OR (Device BETWEEN '2138' AND '2145')	--OFFICE
				OR (Device BETWEEN '2156' AND '2500')	--OFFICE
				OR (Device BETWEEN '2701' AND '2705')	--OFFICE
				OR (Device BETWEEN '2710' AND '2713')	--OFFICE
				OR (Device = '4357')					--OFFICE
				OR(Device BETWEEN '2501' AND '2700')	--VMAIL
				OR (Device BETWEEN '2714' AND '2800')	--VMAIL
		) AS OV ON OV.Description = PHONE_LISTING.PHONE_DESCRIPTION

	--Generate Mobile column
	LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$Employee M ON M.No_ = PHONE_LISTING.EMP_ID
	
	--Generate FAX column
	LEFT OUTER JOIN 
		(
			SELECT		Description, DEVICE AS FAX
			FROM		dbo.PhoneConfigurationDeviceList
			WHERE (Device BETWEEN '2000' AND '2001')
				OR (Device IN ('2121', '2137', '2155'))
				OR (Device = '913-322-6038')
		) AS F ON F.Description = PHONE_LISTING.PHONE_DESCRIPTION

WHERE ((number_type = @PARM_Type) OR (@PARM_Type = 'ALL'))
	AND ((CHARINDEX(@PARM_Name, phone_description) > 0) OR (@PARM_Name = ''))
ORDER BY PHONE_ASSIGNMENT

