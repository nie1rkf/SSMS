IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	SECOND_ID	VARCHAR(25)
	, RACE		VARCHAR(25)
)

INSERT INTO #TBL_TEMP
	VALUES
  ('2700' , 'White')
, ('3300' , 'White')
, ('6271' , 'Black')
, ('6318' , 'Other')
, ('6951' , 'Other')
, ('6956' , 'White')
, ('6960' , 'Black')
, ('6974' , 'Black')
, ('8582' , 'Black')
, ('8847' , 'Other')
, ('9351' , 'Black')
, ('9818' , 'Other')
, ('10414' , 'White')
, ('10472' , 'Other')
, ('10662' , 'Black')
, ('10671' , 'Black')
, ('10878' , 'Other')
, ('10890' , 'Black')
, ('11278' , 'Black')
, ('11284' , 'Other')
, ('11305' , 'White')
, ('11365' , 'Other')
, ('11455' , 'Other')
, ('11517' , 'Other')
, ('11528' , 'Black')
, ('11682' , 'Other')
, ('11747' , 'Other')
, ('11803' , 'Other')
, ('11931' , 'Black')
, ('11941' , 'Black')
, ('11989' , 'White')
, ('11993' , 'White')
, ('12018' , 'Other')
, ('12019' , 'White')
, ('12033' , 'White')
, ('12039' , 'Black')
, ('12057' , 'White')
, ('12058' , 'White')
, ('12168' , 'Other')
, ('13077' , 'White')
, ('13288' , 'White')
, ('13529' , 'Other')
, ('13935' , 'Black')
, ('14176' , 'Other')
, ('14188' , 'Black')
, ('14227' , 'White')
, ('14250' , 'Black')
, ('14274' , 'Black')
, ('14422' , 'White')
, ('14647' , 'Other')
, ('14651' , 'Other')
, ('14653' , 'Other')
, ('14656' , 'Other')
, ('14743' , 'Other')
, ('14993' , 'Black')
, ('15282' , 'Black')
, ('15955' , 'White')
, ('16237' , 'White')
, ('16243' , 'Black')
, ('16244' , 'White')
, ('16256' , 'Black')
, ('16263' , 'Other')
, ('16546' , 'White')
, ('16939' , 'Black')
, ('17055' , 'Other')
, ('17206' , 'Other')
, ('17259' , 'Other')
, ('17671' , 'White')
, ('17673' , 'White')
, ('17678' , 'Black')
, ('17689' , 'Black')
, ('17790' , 'White')
, ('17898' , 'Other')
, ('18174' , 'White')
, ('18628' , 'White')
, ('18629' , 'Other')
, ('18631' , 'White')
, ('19102' , 'Black')
, ('19111' , 'White')
, ('19164' , 'Black')
, ('19320' , 'Black')
, ('19552' , 'Black')
, ('19584' , 'Other')
, ('19739' , 'Other')
, ('20210' , 'White')
, ('20230' , 'Other')
, ('20373' , 'Black')
, ('20556' , 'White')
, ('20839' , 'Black')
, ('20847' , 'White')
, ('21412' , 'Black')
, ('21773' , 'Black')
, ('22321' , 'White')
, ('22361' , 'Black')
, ('23127' , 'Other')
, ('23251' , 'Other')
, ('23695' , 'Black')
, ('24369' , 'White')
, ('24442' , 'Black')
, ('26492' , 'White')
, ('26704' , 'White')
, ('27104' , 'Other')
, ('27134' , 'Other')
, ('27928' , 'Other')
, ('28179' , 'White')
, ('28711' , 'White')
, ('30301' , 'Other')
, ('30636' , 'White')
, ('30637' , 'White')
, ('30963' , 'Other')
, ('32233' , 'Other')
, ('33176' , 'Other')
, ('33482' , 'Black')
, ('33923' , 'Other')
, ('33925' , 'White')
, ('33932' , 'Other')
, ('34247' , 'Other')
, ('34397' , 'White')
, ('34398' , 'White')
, ('34534' , 'White')
, ('34651' , 'Other')
, ('34673' , 'Black')
, ('34824' , 'Other')
, ('34969' , 'White')
, ('36487' , 'White')
, ('36489' , 'Other')
, ('36709' , 'Black')
, ('37600' , 'Other')
, ('37603' , 'Other')
, ('37604' , 'White')
, ('37784' , 'Black')
, ('38082' , 'White')
, ('38083' , 'White')
, ('38970' , 'Other')
, ('38971' , 'White')
, ('39213' , 'White')
, ('41385' , 'Other')
, ('41406' , 'Black')
, ('41674' , 'Black')
, ('41750' , 'Black')
, ('41752' , 'White')
, ('41762' , 'Other')
, ('41829' , 'White')
, ('43264' , 'White')
, ('44047' , 'Black')
, ('44113' , 'Other')
, ('44115' , 'White')
, ('44314' , 'Other')
, ('44431' , 'Other')
, ('45182' , 'White')
, ('45214' , 'White')
, ('46011' , 'Other')
, ('47069' , 'Black')
, ('47712' , 'White')
, ('49328' , 'White')
, ('49330' , 'Other')
, ('49336' , 'Black')
, ('49827' , 'Black')
, ('49952' , 'Other')
, ('50239' , 'White')
, ('50294' , 'White')
, ('50296' , 'Black')
, ('50299' , 'Black')
, ('50307' , 'Black')
, ('50309' , 'White')
, ('50518' , 'Black')
, ('51201' , 'Black')
, ('51202' , 'White')
, ('51215' , 'Black')
, ('51489' , 'Other')
, ('51497' , 'White')
, ('51922' , 'Black')
, ('52081' , 'White')
, ('52555' , 'White')
, ('53929' , 'Other')
, ('53932' , 'Black')
, ('54149' , 'Other')
, ('54151' , 'Black')
, ('54686' , 'White')
, ('55931' , 'Other')
, ('56567' , 'Black')
, ('56843' , 'White')
, ('56850' , 'White')
, ('56916' , 'Black')
, ('56923' , 'Other')
, ('57097' , 'White')
, ('57207' , 'Other')
, ('57650' , 'Other')
, ('57887' , 'Black')
, ('58068' , 'White')
, ('58520' , 'Other')
, ('59300' , 'White')
, ('59305' , 'White')
, ('59307' , 'White')
, ('60009' , 'Black')
, ('60594' , 'Black')
, ('60701' , 'Black')
, ('60706' , 'Black')
, ('61110' , 'Other')
, ('61120' , 'Black')
, ('61888' , 'Other')
, ('63618' , 'White')
, ('64229' , 'Black')
, ('64233' , 'Other')
, ('64674' , 'Black')
, ('64675' , 'Black')
, ('64679' , 'Black')
, ('65143' , 'Black')
, ('65144' , 'White')
, ('65533' , 'White')
, ('65534' , 'Other')
, ('65540' , 'Black')
, ('66209' , 'Other')
, ('66212' , 'Black')
, ('66339' , 'Black')
, ('67296' , 'Black')
, ('68678' , 'Other')
, ('69986' , 'White')
, ('70646' , 'Other')
, ('70935' , 'Other')
, ('70938' , 'Black')
, ('71222' , 'Black')
, ('71781' , 'Black')
, ('71893' , 'Other')
, ('71903' , 'Black')
, ('72004' , 'Other')
, ('72012' , 'White')
, ('72327' , 'Other')
, ('72329' , 'Black')
, ('72969' , 'Black')
, ('73354' , 'Other')
, ('73409' , 'White')
, ('73596' , 'Other')
, ('73709' , 'Black')
, ('74126' , 'Black')
, ('74127' , 'White')
, ('75855' , 'Other')
, ('76547' , 'White')
, ('78760' , 'White')
, ('79309' , 'White')
, ('79503' , 'White')
, ('79675' , 'Other')
, ('80318' , 'Black')
, ('81322' , 'White')
, ('81327' , 'Black')
, ('81654' , 'White')
, ('82262' , 'Other')
, ('83939' , 'White')
, ('85020' , 'Black')
, ('85578' , 'Black')
, ('85900' , 'Black')
, ('86608' , 'Black')
, ('86802' , 'White')
, ('86972' , 'Other')
, ('87972' , 'Black')
, ('89237' , 'White')
, ('89529' , 'Other')
, ('89813' , 'Black')
, ('89814' , 'White')
, ('90709' , 'Black')
, ('91127' , 'Black')
, ('91139' , 'Other')
, ('92021' , 'White')
, ('92349' , 'Black')
, ('94080' , 'White')
, ('94613' , 'Other')
, ('96062' , 'Black')
, ('97997' , 'White')
, ('98359' , 'Other')
, ('100094' , 'Black')
, ('100115' , 'Black')
, ('100191' , 'Black')
, ('102673' , 'White')
, ('102772' , 'Other')
, ('103043' , 'White')
, ('103125' , 'Other')
, ('103322' , 'White')
, ('103559' , 'Other')
, ('103708' , 'Black')
, ('104101' , 'Other')
, ('104132' , 'White')
, ('104283' , 'Other')
, ('104692' , 'White')
, ('104756' , 'Other')
, ('104901' , 'Black')
, ('105006' , 'White')
, ('105007' , 'Other')
, ('105175' , 'Black')
, ('105354' , 'Other')
, ('105436' , 'Black')
, ('105565' , 'Other')
, ('105568' , 'White')
, ('105998' , 'Other')
, ('108437' , 'Other')
, ('108782' , 'Other')
, ('108904' , 'Black')
, ('108942' , 'Other')
, ('109927' , 'Black')
, ('110608' , 'Black')
, ('110734' , 'Other')
, ('110779' , 'White')
, ('111191' , 'Other')
, ('111920' , 'White')
, ('111923' , 'Black')
, ('112249' , 'White')
, ('112251' , 'Black')
, ('112437' , 'Other')
, ('112450' , 'White')
, ('112974' , 'Other')
, ('113873' , 'Black')
, ('114064' , 'White')
, ('114386' , 'Other')
, ('114438' , 'Other')
, ('114684' , 'White')
, ('114978' , 'Other')
, ('115738' , 'Black')
, ('117194' , 'Other')
, ('117310' , 'Other')
, ('117334' , 'White')
, ('119751' , 'Other')
, ('119941' , 'White')
, ('120241' , 'Black')
, ('120250' , 'White')
, ('120410' , 'Black')
, ('120412' , 'Other')
, ('120441' , 'White')
, ('120443' , 'Other')
, ('120530' , 'Other')
, ('120532' , 'Black')
, ('121236' , 'White')
, ('121254' , 'Other')
, ('121595' , 'Other')
, ('121626' , 'Black')
, ('121663' , 'Black')
, ('121680' , 'White')
, ('121988' , 'Other')
, ('122185' , 'Black')
, ('122297' , 'Black')
, ('122431' , 'White')
, ('122461' , 'Black')
, ('122601' , 'White')
, ('122613' , 'Black')
, ('122689' , 'Black')
, ('122913' , 'Other')
, ('123756' , 'Black')
, ('124161' , 'Other')
, ('124164' , 'White')
, ('124186' , 'White')
, ('124262' , 'White')
, ('124278' , 'Black')
, ('124635' , 'White')
, ('124678' , 'White')
, ('125580' , 'White')
, ('126640' , 'Other')
, ('127213' , 'White')



SELECT	T.SECOND_ID
		, (SELECT DESCRIPTION FROM dbo.uf_EXM_ParticipantPosition(P.EMPLOYEE_ID, GETDATE())) AS 'Bid Location'
		, (SELECT DESCRIPTION FROM dbo.uf_EXM_ParticipantDepartment(P.EMPLOYEE_ID, GETDATE())) AS Classification
		, T.RACE
		, P.RACE
		, p.GENDER
		, C.MAX_TEST_DATE_TIME
		, P.EMPLOYEE_ID
		, C.Clearance_Level
FROM #TBL_TEMP T
	INNER JOIN dbo.PERSONNEL P 
	LEFT OUTER JOIN
		(
			SELECT A.Employee_ID
					, M.MAX_TEST_DATE_TIME
					, B.Title AS Clearance_Level
			FROM dbo.EXM_Clearance A
				INNER JOIN dbo.EXM_ClearanceLevels B ON B.Review_Category_ID = A.Review_Category_ID
													AND B.Level_ID = A.Level_ID
				INNER JOIN
					(			
						SELECT	Employee_ID
								, MAX(TEST_DATE + Test_Time) AS MAX_TEST_DATE_TIME
						FROM dbo.EXM_Clearance
						WHERE Review_Category_ID = 2
						GROUP BY Employee_ID
					) M ON M.Employee_ID = A.Employee_ID
						AND M.MAX_TEST_DATE_TIME = A.Test_Date + A.Test_Time
			WHERE A.Review_Category_ID = 2
			--AND A.Employee_ID = '2185576'
			) C ON C.Employee_ID = P.Employee_ID
	
	ON P.SECOND_ID = T.SECOND_ID
							AND P.ORG2_ID = '111225'
order by P.LAST_NAME
		, P.FIRST_NAME
		, P.BIRTH_DATE


SELECT	P.SECOND_ID
		, P.LAST_NAME
		, P.FIRST_NAME
		, (SELECT DESCRIPTION FROM dbo.uf_EXM_ParticipantPosition(P.EMPLOYEE_ID, GETDATE())) AS 'Bid Location'
		, NULL AS Lead
		, (SELECT DESCRIPTION FROM dbo.uf_EXM_ParticipantDepartment(P.EMPLOYEE_ID, GETDATE())) AS Classification
		, NULL AS Shift
		, LEFT(O.ORG_NAME, 3) AS Station
		, NULL AS Hearing
		, NULL AS 'RPP Fit Test'
		, NULL AS 'HEX Chrome'
		, NULL AS 'Confined Space'
		, NULL AS 'Testing Complete'
		, NULL AS 'Date Tested'
		, NULL AS 'Date Expiring'
		, C.MAX_TEST_DATE_TIME AS 'Respirator Clearance Date'
		, P.GENDER
		, P.BIRTH_DATE AS DOB
		, P.RACE
		, NULL AS 'Panel'
		, NULL AS 'Vision'
		, P.EMPLOYEE_ID AS XID
		, C.Clearance_Level
FROM dbo.PERSONNEL P
	LEFT OUTER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = P.ORG9_ID
	LEFT OUTER JOIN
		(
			SELECT A.Employee_ID
					, M.MAX_TEST_DATE_TIME
					, B.Title AS Clearance_Level
			FROM dbo.EXM_Clearance A
				INNER JOIN dbo.EXM_ClearanceLevels B ON B.Review_Category_ID = A.Review_Category_ID
													AND B.Level_ID = A.Level_ID
				INNER JOIN
					(			
						SELECT	Employee_ID
								, MAX(TEST_DATE + Test_Time) AS MAX_TEST_DATE_TIME
						FROM dbo.EXM_Clearance
						WHERE Review_Category_ID = 2
						GROUP BY Employee_ID
					) M ON M.Employee_ID = A.Employee_ID
						AND M.MAX_TEST_DATE_TIME = A.Test_Date + A.Test_Time
			WHERE A.Review_Category_ID = 2
			--AND A.Employee_ID = '2185576'
			) C ON C.Employee_ID = P.Employee_ID
	LEFT OUTER JOIN #TBL_TEMP T ON T.SECOND_ID = P.SECOND_ID
WHERE P.ORG2_ID = '111225'
	AND P.EMPLOYMENT_STATUS = 'Active'
	and T.SECOND_ID IS NULL
	AND P.SECOND_ID IS NOT NULL
order by P.LAST_NAME
		, P.FIRST_NAME
		, P.BIRTH_DATE

--	SELECT * FROM dbo.EXM_Clearance A WHERE Employee_ID = '2185576'