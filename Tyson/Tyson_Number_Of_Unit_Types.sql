SELECT	YR
		, Unit_Type
		, COUNT(*) AS CT
FROM
(
select	CASE WHEN WOH.[Service End Date] BETWEEN '10/1/' + CONVERT(VARCHAR(4), YEAR(WOH.[Service End Date])) AND '9/30/' + CONVERT(VARCHAR(4), YEAR(WOH.[Service End Date]) + 1)
			THEN YEAR(WOH.[Service End Date]) + 1 ELSE YEAR(WOH.[Service End Date]) END AS YR

		--, YEAR(WOH.[Service End Date]) AS RF
		--, WOH.[Service End Date] AS Service_End_Date
		, RSE.Unit_Type
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN Dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
									AND C.[Company No_] = '103984'
	INNER JOIN 
		(
			SELECT DISTINCT [Work Order No_] AS WO_No
					, Type
					, CASE WHEN Type = 1 THEN 'TECH' ELSE Class END AS Unit_Type
			FROM dbo.[Examinetics$Resource Schedule Entry]
			WHERE Type IN (1,2)
				AND Class <> ''
		) RSE ON RSE.WO_No = WOH.No_
WHERE YEAR(WOH.[Service End Date]) BETWEEN 2014 AND 2018
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN')
) X
GROUP BY YR
		, Unit_Type
ORDER BY YR, Unit_Type


--SELECT TOP 1000 *
--FROM dbo.[Examinetics$Resource Schedule Entry]
--ORDER BY DATE DESC
