DECLARE @PARM_WO VARCHAR(20)
SET @PARM_WO = '361147'
--SET @PARM_WO = '470475'

--=======================================================================================================================================
-- New Code
--=======================================================================================================================================
IF OBJECT_ID('tempdb..#TBL_CONTACTS') IS NOT NULL
	DROP TABLE #TBL_CONTACTS

CREATE TABLE #TBL_CONTACTS
(
	Customer_No				VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, Contact_No			VARCHAR(20) COLLATE Latin1_General_100_CI_AS
)

INSERT INTO #TBL_CONTACTS
	SELECT	Customer_No
			, Contact_No
	FROM	
	(
		SELECT	CUS.No_	AS Customer_No
				, CUS.[Report-To Contact No_]	AS Contact_No
		FROM dbo.Examinetics$Customer CUS
		WHERE CUS.No_ = '159790'
	) T

--SELECT * FROM #TBL_CONTACTS

SELECT	Customer_No
		, Contact_No
		, Contact_Name AS Contact_Info1
		, Contact_Info2
FROM
(
	SELECT	CUS.No_ AS Customer_No
			, AC.contact_no AS Contact_No
			, C.[Name]  AS Contact_Name
			, LTRIM(RTRIM(COALESCE(NULLIF(C.[E-Mail], ''), ''))) AS Contact_Info2
	FROM dbo.Examinetics$Customer CUS
		INNER JOIN
			(
				SELECT	Customer_No				
						, Contact_No			
				FROM #TBL_CONTACTS
				UNION
				SELECT	customer_no	AS Customer_No
						, contact_no			AS Contact_No
				FROM dbo.[Examinetics$Additional Contacts]
				WHERE customer_no = '159790'
					AND contact_no <> ''
					AND contact_no NOT IN (SELECT Contact_No FROM #TBL_CONTACTS)
					AND [TYPE] = 'REPORT-TO'
			) AC ON AC.Customer_No = CUS.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = AC.contact_no  
	WHERE C.inactive = 0
) T
