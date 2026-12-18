IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	NAV_DIV_NO		VARCHAR(12)
	, NAV_DIV_NAME	VARCHAR(250)
	, MM_DIV_NAME	VARCHAR(250)
	, NAV_DIST_NO	VARCHAR(12)
	, NAV_DIST_NAME	VARCHAR(250)
	, MM_DIST_NAME	VARCHAR(250)
	, EMAIL			VARCHAR(8000)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	NAV_DIV_NO		VARCHAR(12)
	, NAV_DIV_NAME	VARCHAR(250)
	, MM_DIV_NAME	VARCHAR(250)
	, NAV_DIST_NO	VARCHAR(12)
	, NAV_DIST_NAME	VARCHAR(250)
	, MM_DIST_NAME	VARCHAR(250)
	, EMAIL			VARCHAR(8000)
	, ORG_ID_LIST	VARCHAR(8000)
)

INSERT INTO #TBL_TEMP
VALUES ('140000', 'MID-ATLANTIC DIVISION', '02 Mid Atlantic', '217125', 'MA-VIRGINIA DISTRICT', '10 Virginia Dist', 'Thomas.Greslick@martinmarietta.com;Matt.Bates@martinmarietta.com')
, ('140000', 'MID-ATLANTIC DIVISION', '02 Mid Atlantic', '217119', 'MA-RALEIGH DISTRICT', '20 Raleigh Dist', 'Christopher.Kearnes@martinmarietta.com;Matt.Bates@martinmarietta.com')
, ('140000', 'MID-ATLANTIC DIVISION', '02 Mid Atlantic', '217280', 'MA-MISC MID-ATLANTIC DIV DIST', '25 Misc Mid-Atlantic Div Dist', 'Matt.Bates@martinmarietta.com')
, ('140000', 'MID-ATLANTIC DIVISION', '02 Mid Atlantic', '217120', 'MA-GREENSBORO DISTRICT', '30 Greensboro Dist', 'James.Grissett@martinmarietta.com;Matt.Bates@martinmarietta.com')
, ('140000', 'MID-ATLANTIC DIVISION', '02 Mid Atlantic', '217121', 'MA-CHARLOTTE DISTRICT', '40 Charlotte Dist', 'Jeremy.Cole@martinmarietta.com;Matt.Bates@martinmarietta.com')
, ('140000', 'MID-ATLANTIC DIVISION', '02 Mid Atlantic', '233089', 'MA-SOUTH CAROLINA DISTRICT', '52 South Carolina', 'Ronnie.Constable@martinmarietta.com;Matt.Bates@martinmarietta.com')
, ('140001', 'MIDEAST DIVISION', '03 Mideast', '217126', 'ME-INDIANA DISTRICT', '11 Indiana', 'Jeff.McIntosh@martinmarietta.com')
, ('140001', 'MIDEAST DIVISION', '03 Mideast', '217128', 'ME-MISC MIDEAST DIV DISTRICT', '65 Misc Mideast', 'Jeff.McIntosh@martinmarietta.com;Jody.Thomas@MartinMarietta.com')
, ('140001', 'MIDEAST DIVISION', '03 Mideast', '217127', 'ME-OHIO DISTRICT', '66 Ohio', 'Jenifer.Lehman@martinmarietta.com')
, ('140002', 'SOUTHEAST DIVISION', '05 Southeast', '218351', 'SE-MISC SOUTHEAST DIV DISTRICT', '50 Misc Southeast Div Dist', 'Curt.neth@martinmarietta.com;lola.falowo@martinmarietta.com')
, ('140002', 'SOUTHEAST DIVISION', '05 Southeast', '217130', 'SE-SOUTH GEORGIA DISTRICT', '51 South Georgia Dist', 'Joe.Davis@martinmarietta.com;Curt.neth@martinmarietta.com;lola.falowo@martinmarietta.com')
, ('140002', 'SOUTHEAST DIVISION', '05 Southeast', '217133', 'SE-NORTH GEORGIA DISTRICT', '53 North Georgia Dist', 'Dina.McCreadie@martinmarietta.com;Curt.neth@martinmarietta.com;lola.falowo@martinmarietta.com')
, ('140002', 'SOUTHEAST DIVISION', '05 Southeast', '217134', 'SE-ALABAMA DISTRICT', '72 Alabama', 'Allen.Owen@martinmarietta.com;lola.falowo@martinmarietta.com')
, ('140002', 'SOUTHEAST DIVISION', '05 Southeast', '217131', 'SE-OFFSHORE DISTRICT', '74 Offshore', 'Tim.Hurst@martinmarietta.com;Curt.neth@martinmarietta.com;lola.falowo@martinmarietta.com')
, ('140010', 'MIDWEST DIVISION', '08 Midwest', '', '', '60 Southern Iowa', 'barrett.eller@martinmarietta.com;matt.kapustka@martinmarietta.com;Shondra.mclaughlin@martinmarietta.com')
, ('140010', 'MIDWEST DIVISION', '08 Midwest', '217295', 'MW-ALDEN DISTRICT', '80 Alden', 'barrett.eller@martinmarietta.com;Katie Beardslee@martinmarietta.com;Shondra.mclaughlin@martinmarietta.com')
, ('140010', 'MIDWEST DIVISION', '08 Midwest', '217296', 'MW-DES MOINES DISTRICT', '81 Des Moines', 'barrett.eller@martinmarietta.com;tony.abercrombie@martinmarietta.com;Shondra.mclaughlin@martinmarietta.com')
, ('140010', 'MIDWEST DIVISION', '08 Midwest', '140011', 'MW-MISC MIDWEST DIV DISTRICT', '85 Misc Midwest Div Dist', 'barrett.eller@martinmarietta.com;Shondra.mclaughlin@martinmarietta.com')
, ('140010', 'MIDWEST DIVISION', '08 Midwest', '233087', 'MW-KANSAS CITY DISTRICT', '88 Kansas City', 'barrett.eller@martinmarietta.com;Shondra.mclaughlin@martinmarietta.com')
, ('140005', 'SOUTHWEST DIVISION', '10 Southwest', '218354', 'SW-MISC SOUTHWEST DIV DISTRICT', '54 Misc SW Div Dist', 'jill.raab@martinmarietta.com;Blaine.Gibson@martinmarietta.com')
, ('140005', 'SOUTHWEST DIVISION', '10 Southwest', '217290', 'SW-CENTRAL TX AGG DISTRICT', '55 Central TX Agg Dist', 'Blaine.Gibson@martinmarietta.com')
, ('140005', 'SOUTHWEST DIVISION', '10 Southwest', '217291', 'SW-HOUSTON DISTRICT', '56 Houston Dist', 'diana.carias@martinmarietta.com')
, ('140005', 'SOUTHWEST DIVISION', '10 Southwest', '217292', 'SW-SOUTH TEXAS DISTRICT', '57 South Texas Dist', 'Blaine.Gibson@martinmarietta.com')
, ('140005', 'SOUTHWEST DIVISION', '10 Southwest', '248339', 'SW-N TEXAS/OKLAHOMA DISTRICT', '58 N TX/ OK Dist AGG (TXI)', 'Stephanie Duran@martinmarietta.com;tina.giles@martinmariettta.com')
, ('140005', 'SOUTHWEST DIVISION', '10 Southwest', '217301', 'SW-SOUTHWEST TRANSPORTATION', '59 SW Transportation', 'Blaine.Gibson@martinmarietta.com')
, ('140005', 'SOUTHWEST DIVISION', '10 Southwest', '217300', 'SW-ARKANSAS DISTRICT', '78 Ark Dist (Some RM)', 'Jeff.Cross@martinmarietta.com;tonya.White@martinmarietta.com')
, ('223832', 'ROCKY MOUNTAIN DIVISION', '18 Rocky Mountain Div', '248342', 'RM-ROCKY MOUNTAIN AGG', '68 Rocky Mountain Agg', 'john.byars@martinmarietta.com;Preston.Kunkel@martinmarietta.com')
, ('223832', 'ROCKY MOUNTAIN DIVISION', '18 Rocky Mountain Div', '248343', 'RM-ROCKY MOUNTAIN ASPHT/PAV', '69 Rocky Mountain Asphalt/Paving', 'john.byars@martinmarietta.com;Jeremey.Marrs@martinmarietta.com;austin.smith@martinmarietta.com;eddie.olvia@martinmarietta.com')
, ('223832', 'ROCKY MOUNTAIN DIVISION', '18 Rocky Mountain Div', '248344', 'RM-ROCKY MOUNTAIN READY MIX', '70 Rocky Mountain  (RM)', 'john.byars@martinmarietta.com;Preston.Kunkel@martinmarietta.com;Jeremey.Marrs@martinmarietta.com;aaron.fuller@martinmarietta.com')
, ('223832', 'ROCKY MOUNTAIN DIVISION', '18 Rocky Mountain Div', '248345', 'RM-MISC ROCKY MOUNTAIN DIVDIST', '71 Misc Rocky Mountain Div Dist', 'john.byars@martinmarietta.com;eddie.olvia@martinmarietta.com;Preston.Kunkel@martinmarietta.com;Jeremey.Marrs@martinmarietta.com')
, ('244441', 'CEMENT AND SW RM DIVISION', '20 Cement Division', '248334', 'CSW-ARKLATEX DISTRICT', '38 ArkLaTex ', 'Eddie.Lindsey@martinmarietta.com;danny.snyder@martinmarietta.com;Terry.Doyle@martinmarietta.com')
, ('244441', 'CEMENT AND SW RM DIVISION', '20 Cement Division', '256037', 'CSW-MID-CENTRAL DISTRICT', '39 Mid-Central Dist', 'Malinda.feola@martinmarietta.com;andrew.elizarraraz@martinmarietta.com')
, ('244441', 'CEMENT AND SW RM DIVISION', '20 Cement Division', '248331', 'CSW-DFW DISTRICT', '41 Northeast Dist', 'Michelle.Betts@martinmarietta.com;Mark.Moore@martinmarietta.com;Justin.Gutierrez@MartinMarietta.com')
, ('244441', 'CEMENT AND SW RM DIVISION', '20 Cement Division', '248330', 'CSW-NORTHEAST DISTRICT', '42 Northeast Dist (RM)', 'Eddie.Lindsey@martinmarietta.com;Danny.Snyder@martinmarietta.com;Terry.Doyle@martinmarietta.com')
, ('244441', 'CEMENT AND SW RM DIVISION', '20 Cement Division', '248338', 'CSW-SOUTH METRO DISTRICT', '43 South Metro  ', 'chad.savoy@martinmarietta.com;Jonathan.sirmon@martinmarietta.com;Tanya.Brickle@martinmarietta.com')
, ('244441', 'CEMENT AND SW RM DIVISION', '20 Cement Division', '248337', 'CSW-CTM DISTRICT', '43 South Metro MCRM (TXI)', 'chad.savoy@martinmarietta.com;Jonathan.sirmon@martinmarietta.com;Tanya.Brickle@martinmarietta.com')
, ('244441', 'CEMENT AND SW RM DIVISION', '20 Cement Division', '245123', 'CSW-CENTRAL/SE DISTRICT', '44 Central/SE District', 'howard.smith@martinmarietta.com;diana.carias@martinmarietta.com;Terry.Doyle@martinmarietta.com')
, ('244441', 'CEMENT AND SW RM DIVISION', '20 Cement Division', '233088', 'CSW-SW RM REGION DISTRICT', '45 SW RM Region Dist', 'jess.gandy@martinmarietta.com;justin.gutierrez@martinmarietta.com')
, ('244441', 'CEMENT AND SW RM DIVISION', '20 Cement Division', '253585', 'CSW-N. TEXAS CEMENT DISTRICT', '61 N Texas Cement Dist', 'stefanie.gaines@martinmarietta.com;Brad.Tucker@martinmarietta.com;Larry.ratliff@martinmarietta.com')
, ('244441', 'CEMENT AND SW RM DIVISION', '20 Cement Division', '245145', 'CSW-MISC CEMENT DIV DISTRICT', '63 Misc Cement Div Dist', 'stefanie.gaines@martinmarrietta.com')
, ('244441', 'CEMENT AND SW RM DIVISION', '20 Cement Division', '246730', 'CSW-S. TEXAS CEMENT DISTRICT', '64 South Texas Cement Dist', 'stefanie.gaines@martinmarietta.com;Jimmy.nance@martinmarietta.com;Larry.ratliff@martinmarietta.com')
, ('214983', 'MAGNESIA SPECIALTIES DIVISION', '95 Magnesia Spec', '244535', 'MS-MAG SPEC CHEMICALS', '82 Mag Spec-Chemicals', 'Shane.Surd@martinmarietta.com')
, ('214983', 'MAGNESIA SPECIALTIES DIVISION', '95 Magnesia Spec', '244560', 'MS-MAG SPEC LIME & STONE', '83 Mag Spec - Lime & Stone', 'samantha.anderson@martinmariatta.com')
, ('214983', 'MAGNESIA SPECIALTIES DIVISION', '95 Magnesia Spec', '244609', 'MM-MAG-MAG SPEC-SPEC DIST', '95 Mag Spec - Dist', 'Shane.Surd@martinmarietta.com')
, ('140007', 'CORPORATE DIVISION', '99 Corporate', '216602', 'MM-CORP-SALS', '99 Salisbury Shop', 'james.grissett@martinmarrietta.com;Cindy.Ridenhour@martinmarietta.com')

INSERT INTO #TBL_FINAL
	SELECT	NAV_DIV_NO		
			, NAV_DIV_NAME	
			, MM_DIV_NAME	
			, NAV_DIST_NO	
			, NAV_DIST_NAME	
			, MM_DIST_NAME	
			, EMAIL
			, STUFF((	SELECT ',' + ORG_ID
						FROM dbo.EXM_ORGINFO
						WHERE COMPANY = '100813'
							AND NAVISION_PARENT_ORG_ID = T.NAV_DIST_NO
							AND INACTIVE = 0
						FOR XML PATH('')),1,1,''
					) AS ORG_ID_LIST
	FROM #TBL_TEMP T
	WHERE NAV_DIST_NO <> ''

SELECT	NAV_DIV_NO		
		, NAV_DIV_NAME	
		, MM_DIV_NAME	
		, 'Shift Followup Report for ' + MM_DIV_NAME + ' - District(s) ' + MM_DIST_NAME_LIST AS EMAIL_SUBJECT
		, 'Please use the Shift Follow-up report for retesting of STS REC/STS cases only.' + CHAR(10)
			+ 'Regarding confirmed REC/STS cases after retesting - Company procedures remain the same regarding follow-up of potential confirmed recordable shifts.' + CHAR(10)
			+ 'SOMA/Dr. Blume will review the REC cases during the year and will communicate the final determination at the completion of the review.' + CHAR(10)
			+ 'Any confirmed recordable cases at the conclusion of the review process will be communicated directly to HR.' + CHAR(10)
			+ 'There is no need to submit the Examinetics Recordable Shift Questionnaire unless requested by SOMA.' AS EMAIL_COMMENT
		, EMAIL
		, MM_DIST_NAME_LIST
		, ORG_ID_LIST
FROM
(
	SELECT	DISTINCT NAV_DIV_NO		
			, NAV_DIV_NAME	
			, MM_DIV_NAME
			, EMAIL
			, STUFF((	SELECT ', ' + MM_DIST_NAME
						FROM #TBL_FINAL
						WHERE NAV_DIV_NO = T.NAV_DIV_NO
							AND EMAIL = T.EMAIL
						FOR XML PATH('')),1,1,''
					) AS MM_DIST_NAME_LIST
			, STUFF((	SELECT ',' + ORG_ID_LIST
						FROM #TBL_FINAL
						WHERE NAV_DIV_NO = T.NAV_DIV_NO
							AND EMAIL = T.EMAIL
						FOR XML PATH('')),1,1,''
					) AS ORG_ID_LIST
	FROM #TBL_FINAL T
) X
ORDER BY MM_DIV_NAME
		, MM_DIST_NAME_LIST