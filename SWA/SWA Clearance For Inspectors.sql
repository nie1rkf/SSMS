IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	SECOND_ID	VARCHAR(25)
)

INSERT INTO #TBL_TEMP
VALUES  ('69983')
, ('14644')
, ('37224')
, ('73574')
, ('47705')
, ('49828')
, ('49829')
, ('21667')
, ('18055')
, ('50295')
, ('22920')
, ('50511')
, ('22282')
, ('33852')
, ('41373')
, ('3580')
, ('66130')
, ('34455')
, ('13795')
, ('15354')
, ('50786')
, ('11368')
, ('73577')
, ('33626')
, ('54639')
, ('9180')
, ('56279')
, ('55124')
, ('16948')
, ('24644')
, ('41377')
, ('62338')
, ('20790')
, ('34581')
, ('34463')
, ('68275')
, ('31352')
, ('51209')
, ('21782')
, ('30818')
, ('34724')
, ('72322')
, ('73358')
, ('50517')
, ('71896')
, ('17071')
, ('39211')
, ('41384')
, ('73285')
, ('56126')
, ('36004')
, ('50520')
, ('14668')
, ('74087')
, ('31313')
, ('69996')
, ('73286')
, ('49332')
, ('69997')
, ('59649')
, ('58072')
, ('69998')
, ('41394')
, ('68035')
, ('27799')
, ('48966')
, ('34118')
, ('47706')
, ('38279')
, ('30665')
, ('65825')
, ('33456')
, ('34540')
, ('44668')
, ('68278')
, ('18111')
, ('23211')
, ('34517')
, ('31353')
, ('41391')
, ('73064')
, ('55419')
, ('75437')
, ('72798')
, ('34537')
, ('11997')
, ('10889')
, ('8560')
, ('43197')
, ('73292')
, ('11951')


SELECT	Employee_ID
		, SECOND_ID
		, LAST_NAME
		, FIRST_NAME
		, [2013], [2014], [2015], [2016], [2017], [2018], [2019]
FROM
(
	SELECT C.Employee_ID
			, p.SECOND_ID
			, P.LAST_NAME
			, P.FIRST_NAME
			, YEAR(C.Test_Date) AS TEST_YR
			, CASE WHEN CL.Title = 'Administratively Deferred' THEN 'Admin Def' ELSE CL.Title END AS Clearance_Title
	FROM dbo.EXM_Clearance C
		INNER JOIN
			(
				SELECT Employee_ID
						, YEAR(Test_Date) AS TEST_YR
						, MAX(TEST_DATE) AS MAX_TEST_DATE
				FROM dbo.EXM_Clearance
				WHERE Review_Category_ID = 2
				GROUP BY Employee_ID
						, YEAR(Test_Date) 
			) M ON M.Employee_ID = C.Employee_ID
				AND M.MAX_TEST_DATE = C.Test_Date
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.Employee_ID
		INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
											AND CL.Level_ID = C.Level_ID
	WHERE C.Review_Category_ID = 2
	AND C.Employee_ID IN (
	SELECT EMPLOYEE_ID
	FROM dbo.PERSONNEL
	WHERE ORG2_ID = '111225'
		AND SECOND_ID IN (SELECT SECOND_ID FROM #TBL_TEMP))
		--AND C.Employee_ID = '2185450'
) X
PIVOT
(
	MAX(Clearance_Title) FOR TEST_YR IN ([2013], [2014], [2015], [2016], [2017], [2018], [2019])
) P
ORDER BY LAST_NAME
		, FIRST_NAME


--SELECT *
--FROM dbo.EXM_Clearance
--WHERE Employee_ID = '2185450'

