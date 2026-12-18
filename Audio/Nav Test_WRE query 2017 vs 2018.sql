IF OBJECT_ID('tempdb..#TBL_Client_Exceptions') IS NOT NULL
	DROP TABLE #TBL_Client_Exceptions

CREATE TABLE #TBL_Client_Exceptions
(
	ORG2_ID		VARCHAR(12)
	, ORG2_NAME	VARCHAR(50)
)

PRINT 'INSERT INTO #TBL_Client_Exceptions: ' + CONVERT(VARCHAR(27), GETDATE())
INSERT INTO #TBL_Client_Exceptions (ORG2_ID)
	VALUES
('100392')
, ('100500')
, ('100577')
, ('100692')
, ('100696')
, ('100783')
, ('100813')
, ('100845')
, ('100888')
, ('100913')
, ('100921')
, ('100946')
, ('100960')
, ('100968')
, ('100983')
, ('102050')
, ('102096')
, ('102110')
, ('102140')
, ('102154')
, ('102186')
, ('102232')
, ('102320')
, ('102354')
, ('102394')
, ('102425')
, ('102457')
, ('102489')
, ('102936')
, ('103145')
, ('103146')
, ('103180')
, ('103184')
, ('103192')
, ('103202')
, ('103203')
, ('103207')
, ('103977')
, ('103984')
, ('104038')
, ('104320')
, ('104320')
, ('104579')
, ('110016')
, ('110390')
, ('110522')
, ('110525')
, ('110543')
, ('110544')
, ('110609')
, ('110630')
, ('110654')
, ('110697')
, ('110752')
, ('110758')
, ('110784')
, ('110803')
, ('110865')
, ('110904')
, ('111016')
, ('111225')
, ('111248')
, ('111251')
, ('111279')
, ('111419')
, ('111426')
, ('111564')
, ('111612')
, ('111741')
, ('111766')
, ('111786')
, ('112122')
, ('112151')
, ('112267')
, ('112304')
, ('112690')
, ('112923')
, ('112993')
, ('113056')
, ('113060')
, ('113274')
, ('161213')
, ('161468')
, ('203910')
, ('102293')
, ('112676')
, ('112038')
, ('104455')
, ('100656')
, ('102113')


SELECT WOL.Type
		, WOL.No_ AS No
		, COUNT(WOL.[Work Order No_]) AS WO_CT
		, SUM(WOL.[No_ Serviced]) AS Serviced
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND ((WOL.Type = 'TEST' AND WOL.No_ = '5070') 
														OR (WOL.Type = 'PANEL' AND WOL.No_ = '00200' AND WOL.[No_ Scheduled] <= 10))

WHERE WOH.[Service Start Date] BETWEEN '11/20/2017' AND '12/12/2017'
	AND C.[Company No_] NOT IN (SELECT ORG2_ID COLLATE Latin1_General_100_CI_AS FROM #TBL_Client_Exceptions)
GROUP BY  WOL.Type
		, WOL.No_

SELECT WOL.Type
		, WOL.No_ AS No
		, COUNT(WOL.[Work Order No_]) AS WO_CT
		, SUM(WOL.[No_ Serviced]) AS Serviced
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND ((WOL.Type = 'TEST' AND WOL.No_ = '5070') 
														OR (WOL.Type = 'PANEL' AND WOL.No_ = '00200' AND WOL.[No_ Scheduled] <= 10))

WHERE WOH.[Service Start Date] BETWEEN '11/19/2018' AND '12/11/2018'
	AND C.[Company No_] NOT IN (SELECT ORG2_ID COLLATE Latin1_General_100_CI_AS FROM #TBL_Client_Exceptions)


GROUP BY  WOL.Type
		, WOL.No_
