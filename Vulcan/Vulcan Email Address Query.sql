--SELECT Cust.No_
--		, Cust.Name
--		, [Billing Contact No_]
--		, [Bill-to Customer No_]
--		, [Report-To Contact No_]
--		, RT_AD.*
--FROM dbo.Examinetics$Customer Cust
--	INNER JOIN dbo.Examinetics$Contact Co ON Co.No_ = Cust.company_no
--	LEFT OUTER JOIN dbo.[Examinetics$Additional Contacts] RT_AD ON RT_AD.Contact_no = Cust.[Report-To Contact No_]
--															AND RT_AD.Customer_no = Cust.No_
--WHERE Cust.No_ = '248148'

SELECT DISTINCT C.No_		AS Division_No
		, C.Name	AS Division_Name
		--, Cust.No_ 	AS Customer_No
		--, Cust.Name	AS Customer_Name
		, Cust.[Report-To Contact No_]	AS Report_To_No
		, R.Name		AS Report_To_Name
		, R.[E-Mail]	AS Report_To_Email
		--, AC.contact_no
		--, AC_Name.No_ AS AC_No
		--, AC_Name.Name	AS AC_Name
		--, AC_Name.[E-Mail] AS AC_Email
FROM dbo.Examinetics$Contact C
	INNER JOIN dbo.Examinetics$Customer Cust 
		INNER JOIN dbo.Examinetics$Contact R ON R.No_ = CUST.[Report-To Contact No_]
		--LEFT OUTER JOIN dbo.[Examinetics$Additional Contacts] AC
		--	INNER JOIN dbo.Examinetics$Contact AC_Name ON AC_Name.No_ = AC.Contact_no
		--			ON AC.customer_no = Cust.No_
		--				AND AC.Contact_no = Cust.[Report-To Contact No_]
		--				AND AC.Type = 'REPORT-TO'
						--AND AC.contact_no IS NOT NULL
			ON Cust.[Facility No_] = C.No_
				AND Cust.Inactive = 0
WHERE C.[Company No_] = '112936'
	--AND C.[Facility No_] = ''
	AND C.Type = 2
	--AND AC.contact_no IS NOT NULL
	--AND C.No_ = '248148'


