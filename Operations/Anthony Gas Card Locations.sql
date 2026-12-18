
SELECT *
FROM
(
	SELECT	No_ AS Unit_No
	FROM dbo.[Examinetics$Fixed Asset]
	WHERE Blocked = 0
		AND Inactive = 0
		AND [Resource Type] = 2
		AND [Resource Group No_] IN ('4-MAN UNIT', '8-MAN UNIT', 'MMP-UNIT')
) X
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT WOH.No_ AS WO_No
					, WOH.[Customer No_]
					, WOH.[Customer Name]
					, WOH.[Service Address]
					, WOH.[Service City]
					, WOH.[Service State]
					, WOH.[Service Post Code]
					, U.UNIT_No
					, O.OHS_Name
					, O.Address
					, O.City
					, O.ST
					, O.ZIP_CODE
					, O.CellPhone
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN
					(
						SELECT	DISTINCT [Work Order No_] AS WO_No
								, No_	AS UNIT_No
						FROM dbo.[Examinetics$Resource Schedule Entry]
						WHERE Date = '4/24/2017'
							AND Type = 2
							AND Purpose = 'SHIFT'
							AND No_ <> ''
					) U ON U.WO_No = WOH.No_
				INNER JOIN
					(
						SELECT	[Work Order No_] AS WO_No
								, Description	AS OHS_Name
								, E.Address
								, E.City
								, E.County AS ST
								, E.[Post Code] AS ZIP_CODE
								, E.[Mobile Phone No_] AS CellPhone
						FROM dbo.[Examinetics$Resource Schedule Entry] A
							INNER JOIN dbo.[Examinetics$Employee] E 
								INNER JOIN dbo.[Examinetics$Resource] R ON R.No_ = E.No_
																	AND R.placeholder = 0
									ON E.No_ = A.No_
						WHERE A.Date = '4/24/2017'
							AND A.Type = 1
							AND A.Purpose = 'SHIFT'
							AND A.No_ <> ''
					) O ON O.WO_No = WOH.No_
			WHERE WOH.[Service Start Date] = '4/24/2017'
	) W ON W.UNIT_No = X.Unit_No
ORDER BY X.UNIT_No
