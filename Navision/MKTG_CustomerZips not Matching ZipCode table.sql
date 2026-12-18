SELECT	DISTINCT C1.No_ AS CUSTOMER_NO
		, C1.Type
		, C1.Address
		, C1.City
		, Z1.CITY AS ZIP_CITY
		, C1.County AS CONTACT_STATE
		, C1.[Post Code]
		, Z1.ZIP_CODE
		, X.ZIP_CODE
FROM dbo.[Examinetics$Contact] C1
	INNER JOIN dbo.EXM_ZipCode Z1 ON Z1.ZIP_CODE = C1.[Post Code]
	LEFT OUTER JOIN
		(
			SELECT	C.No_ AS CUSTOMER_NO
					, C.County AS CONTACT_STATE
					, Z.STATE	AS STATE
					, C.[Post Code]
					, Z.ZIP_CODE
			FROM dbo.[Examinetics$Contact] C
				LEFT OUTER JOIN dbo.EXM_ZipCode Z ON Z.STATE = C.County
												AND (Z.CITY = C.City
													OR Z.CITY_ALIAS_NAME = C.CITY)
												AND Z.ZIP_CODE = C.[Post Code]
		) X ON X.CUSTOMER_NO = C1.No_
--WHERE C1.No_ = '222909'
WHERE  C1.County <> ''
	AND C1.County NOT IN ('AB', 'AE', 'AK', 'AL', 'AR', 'BC', 'CO', 'MB', 'ON', 'QC', 'SK', 'NB', 'NS', 'MD')
	AND CHARINDEX('-', C1.[Post Code]) = 0
	--AND C1.County = 'CO'
	AND LEN(C1.[Post Code]) > 2
	AND C1.Inactive = 0
	AND C1.Type = 2
	AND C1.Address <> ''
	AND X.ZIP_CODE IS NULL

ORDER BY CONTACT_STATE
		, City

SELECT *
FROM dbo.EXM_ZipCode
WHERE STATE = 'TX'
--	--AND CITY LIKE 'west palm%'
--ORDER BY CITY
AND CITY = 'Grand Prairie'
--AND ZIP_CODE = '70057'

/*


	UPDATE dbo.[Examinetics$Contact]
	SET [Post Code] = '54016'
	WHERE NO_ IN ('238989')


	UPDATE dbo.[Examinetics$Contact]
	SET CITY = 'LIBERTY'
	WHERE NO_ IN ('228799')

*/
/*

UPDATE T
SET T.CITY = Z.CITY
FROM dbo.[Examinetics$Contact] T
	INNER JOIN dbo.EXM_ZipCode Z ON T.[Post Code] = Z.ZIP_CODE
WHERE T.No_ IN (
 '243613'
, '218281'
, '242676'
, '241230'
, '242680'
, '242690'
, '239263'
, '221030'
, '239705'
, '243280'
, '222954'
, '230057'
, '223770'
, '219140'
, '233191'
, '158810'
, '158927'
, '223119'
, '230930'
, '217881'
, '158820'
, '242750'
, '242750'
, '242751'
, '158819'
, '236023'
, '242754'
, '242755'
, '242755'
, '158828'
, '223585'
, '241616'
, '242757'
, '243962'
, '241303'
, '243336'
, '242760'
, '242763'
, '218869'
, '219158'
, '232786'
, '239988'
, '222975'
, '223159'
, '158958'
, '219443'
)

*/

		--SELECT *
		--FROM dbo.[Examinetics$Contact]
		--WHERE NO_ = '228799'

		
			
	