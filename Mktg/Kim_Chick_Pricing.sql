
SELECT DISTINCT /* CON.NamE, CON.Inactive, */ PL.panel_no, PL.description, P.price, C.contract_type
FROM dbo.Examinetics$Pricing P
	INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC ON CC.Contract_No = P.contract_no COLLATE Latin1_General_100_CI_AS
	INNER JOIN dbo.Examinetics$Contract C ON C.contract_no = CC.Contract_No COLLATE Latin1_General_100_CI_AS
	--INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = C.customer_no
	INNER JOIN Examinetics$panel PL ON PL.panel_no = P.product_no
WHERE P.contract_no <> 'DEFAULT'
--AND P.type = 'PANEL'
AND price > 0
AND PL.description NOT IN ('AudioTest: Customer Submitted Data', 'RespCLR - Online Questionnaire', 'Respirator: Customer Submitted Data', 'Lead,ZPP')
AND C.contract_type NOT IN ('CLIENT CONTRACT')
ORDER BY PL.description
--AND PL.description = 'RespCLR - Paper Questionnaire'
--SELECT * FROM Examinetics$test

--SELECT * FROM Examinetics$panel