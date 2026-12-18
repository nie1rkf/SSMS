SELECT	DISTINCT R.No_		AS OHS_ID
		, R.Name	AS OHS_NAME
		--, R.*
		--, X.*
FROM dbo.Examinetics$Resource R
	LEFT OUTER JOIN
		(
			SELECT RR.target		AS OHS_ID
					, RR.region_no
					, REG.owner			AS ASSIGNED_AE
					, REG.date_start	AS date_start
					, REG.date_stop		AS date_stop
			FROM dbo.Examinetics$region_rule RR												
				INNER JOIN dbo.Examinetics$region_mgmt REG ON REG.region_no = RR.region_no
														AND REG.date_start <= '2015-08-23 00:00:00.000'
														AND (NULLIF(REG.date_stop, '1/1/1753') IS NULL  OR REG.date_stop > '2015-08-23 00:00:00.000')
							
			WHERE RR.TYPE = 'PERSON'
		) X ON X.OHS_ID = R.No_
WHERE R.Blocked =  0
	AND X.OHS_ID IS NULL
	AND R.[Resource Group No_] <> ''
	AND (R.Name NOT LIKE ('Nurse%')
	 AND R.Name NOT LIKE ('Physician%'))
		
				
					--AND R.Name LIKE '%Uhde%'

				ORDER BY R.Name