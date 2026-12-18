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
VALUES	  ('140000', 'MM-MA-MID ATLANTIC DIVISION', '02 Mid Atlantic', '217125', 'MM-MA-VA-VIRGINIA DIST', '10 Virginia Dist', 'thomas.greslick@martinmarrietta.com;Matt.bates@martinmarrietta.com')
		, ('140000', 'MM-MA-MID ATLANTIC DIVISION', '02 Mid Atlantic', '217119', 'MM-MA-RD-RALEIGH DIST', '20 East Carolina', 'christopher.kearnes@martinmarrietta.com;Matt.bates@martinmarrietta.com')
		, ('140000', 'MM-MA-MID ATLANTIC DIVISION', '02 Mid Atlantic', '217280', 'MM-MA-MA-MID ATLANTIC DIST', '25 Mid Atlantic', 'Matt.bates@martinmarrietta.com')
		, ('140000', 'MM-MA-MID ATLANTIC DIVISION', '02 Mid Atlantic', '217120', 'MM-MA-GRD-GREENSBORO DIST', '30 West Carolina', 'james.grissett@martinmarrietta.com;Matt.bates@martinmarrietta.com')
		, ('140000', 'MM-MA-MID ATLANTIC DIVISION', '02 Mid Atlantic', '217121', 'MM-MA-CW-CAROLINA W CHARLOTTE', '40 Carolina West Charlotte', 'jeremy.cole@martinmarrietta.com;Matt.bates@martinmarrietta.com')
		, ('140000', 'MM-MA-MID ATLANTIC DIVISION', '02 Mid Atlantic', '233089', 'MM-MA-SC-S CAROLINA DIST', '52 South Carolina', 'jeremy.cole@martinmarrietta.com;Matt.bates@martinmarrietta.com')
		, ('140001', 'MM-ME-MID EAST DIVISION', '03 Mideast', '217126', 'MM-ME-IN-INDIANA DISTRICT', '11 Indiana', 'jeff.mcintosh@martinmarietta.com')
		, ('140001', 'MM-ME-MID EAST DIVISION', '03 Mideast', '217128', 'MM-ME-MISC MIDEAST (MISC)', '65 Misc Mideast', 'jenifer.lehman@martinmarietta.com')
		, ('140001', 'MM-ME-MID EAST DIVISION', '03 Mideast', '217127', 'MM-ME-OH-OHIO DISTRICT', '66 Ohio', 'jenifer.lehman@martinmarietta.com')
		, ('140002', 'MM-SE-SOUTHEAST DIVISION', '05 Southeast', '218351', 'MM-SE-MISC SE DISTRICT', '50 Misc Southeast', 'carlton.brady@martinmarietta.com;lola.falowo@martinmarietta.com')
		, ('140002', 'MM-SE-SOUTHEAST DIVISION', '05 Southeast', '217130', 'MM-SE-SOUTH GEORGIA (SGA)', '51 South Georgia', 'joe.davis@martinmarrietta.com;carlton.brady@martinmarietta.com;lola.falowo@martinmarietta.com')
		, ('140002', 'MM-SE-SOUTHEAST DIVISION', '05 Southeast', '217133', 'MM-SE-NORTH GEORGIA DISTRICT', '53 North Georgia', 'dina.mccreadie@martinmarrietta.com;carlton.brady@martinmarietta.com;lola.falowo@martinmarietta.com')
		, ('140002', 'MM-SE-SOUTHEAST DIVISION', '05 Southeast', '217134', 'MM-SE-ALABAMA DISTRICT', '72 Alabama', 'allen.owen@martinmarrietta.com;carlton.brady@martinmarietta.com;lola.falowo@martinmarietta.com')
		, ('140002', 'MM-SE-SOUTHEAST DIVISION', '05 Southeast', '217131', 'MM-SE-OFFSHORE DISTRICT', '74 Offshore', 'tim.hurst@martinmarrietta.com;carlton.brady@martinmarietta.com;lola.falowo@martinmarietta.com')
		, ('140010', 'MM-MW-MID WEST DIVISION', '08 Midwest', '', '', '60 Southern Iowa', 'Thomas.nelson@martinMarietta.com;Barrett.Eller@martinmarietta.com;Shondra.mclaughlin@martinmarietta.com,dale.hittle@martinmarietta.com')
		, ('140010', 'MM-MW-MID WEST DIVISION', '08 Midwest', '217295', 'MM-MW-ALDEN DISTRICT', '80 Alden', 'Thomas.nelson@martinMarietta.com;Barrett.Eller@martinmarietta.com;Shondra.mclaughlin@martinmarietta.com;barrett.eller@martinmarietta.com')
		, ('140010', 'MM-MW-MID WEST DIVISION', '08 Midwest', '217296', 'MM-MW-DES MOINES DISTRICT', '81 Des Moines', 'Thomas.nelson@martinMarietta.com;Barrett.Eller@martinmarietta.com;Shondra.mclaughlin@martinmarietta.com;dale.hittle@martinmarietta.com;tony.abercrombie@martinmarietta.com')
		, ('140010', 'MM-MW-MID WEST DIVISION', '08 Midwest', '217135', 'MM-MW-MISC', '85 Misc Midwest', 'Thomas.nelson@martinMarietta.com;Barrett.Eller@martinmarietta.com;Shondra.mclaughlin@martinmarietta.com')
		, ('140010', 'MM-MW-MID WEST DIVISION', '08 Midwest', '233087', 'MM-MW-KANSAS CITY DISTRICT', '88 Kansas City', 'Thomas.nelson@martinMarietta.com;Barrett.Eller@martinmarietta.com;Shondra.mclaughlin@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256037', 'MM-SW-MIDCENTRAL READY MIX', '39 Mid Central Ready Mix ', 'Danny.snyder@martinmarietta.com;Malinda.feola@martinmarietta.com;andrew.elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '248331', 'MM-SW-DFW-NTRM DISTRICT', '41 DFW DIST (RM) NTRM (TXI)', 'Michelle.Betts@martinmarietta.com;Mark.Moore@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '248334', 'MM-SW-LARM', '42 Northeast Dist (RM) NE LARM (TXI RM) NE ARK (TXI RM)', 'Eddie.Lindsey@martinmarrietta.com;Terry.Doyle@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '248333', 'MM-SW-NE-ETRM', '42 Northeast Dist (RM) NE ETRM (TXI) NE NERM (TXI)', 'Danny.Snyder@martinmarietta.com;Terry.Doyle@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256037', 'SW-MCRM', '43 South Metro  ', 'chad.savoy@martinmarietta.com;Jonathan.sirmon@martinmarietta.com;Terry.Doyle@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '248337', 'MM-SW-CTRM', '43 South Metro MCRM (TXI)', 'Jonathan.sirmon@martinmarietta.com;Stacey.Carrales@martinmarietta.com;Terry.Doyle@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '248338', 'MM-SW-CTL-SERM', '44 Central SouthEast SERM (TXI) MCRM (TXI)', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;howard.smith@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '233088', 'MM-SW-RM REGION', '45 SW RM Region (TXI)', 'Michelle.Betts@martinmarietta.com;kay.scott@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '218354', 'MM-SW-MISC SW DIV DISTRICT', '54 Misc SW Div Dist', 'jill.raab@martinmarietta.com;Blaine.Gibson@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '217290', 'MM-SW-SAD-SAN ANTONIO DISTRICT', '55 San Antonio (some RM)', 'adam.Hult@Martinmarietta.com;Blaine.Gibson@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '217291', 'MM-SW-HD-HOUSTON DISTRICT', '56 Houston Dist', 'diana.carias@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '217292', 'MM-SW-STX-SOUTH TX DISTRICT', '57 South Texas Dist.', 'adam.Hult@Martinmarietta.com;Blaine.Gibson@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '140004', 'MM-SW-NTXOK-N TX/OKLAHOMA DIST', '58 N TX/ OK Dist AGG (TXI)', 'Stephanie Duran@martinmarietta.com;tina.giles@martinmariettta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '217301', 'MM-SW-AR-SW TRANSPORTATION', '59 SW Transportation', 'adam.Hult@Martinmarietta.com;Blaine.Gibson@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '217300', 'MM-SW-AR-ARKANSAS DISTRICT', '78 Ark Dist (Some RM) AGG (TXI)  S & G', 'Jeff.Cross@martinmarietta.com;tonya.White@martinmarietta.com')
		, ('223832', 'MM-RMTN-ROCKY MTN DIVISION', '18 Rocky Mountain Div', '248342', 'MM-RMTN-RMTN AGG', '68 Rocky Mountain Agg.', 'john.byars@martinmarietta.com;Preston.Kunkel@martinmarietta.com;Jeremey.Marrs@martinmarietta.com')
		, ('223832', 'MM-RMTN-ROCKY MTN DIVISION', '19 Rocky Mountain Div', '248343', 'MM-RMTN-RMTN ASP', '69 Rocky Mountain Asphalt/Paving', 'john.byars@martinmarietta.com;eddie.olvia@martinmarietta.com;Preston.Kunkel@martinmarietta.com;Jeremey.Marrs@martinmarietta.com')
		, ('223832', 'MM-RMTN-ROCKY MTN DIVISION', '19 Rocky Mountain Div', '248344', 'MM-RMTN-RMTN (RM)', '70 Rocky Mountain  (RM)', 'john.byars@martinmarietta.com;jane.andrews@martinmarietta.com;Preston.Kunkel@martinmarietta.com;Jeremey.Marrs@martinmarietta.com')
		, ('223832', 'MM-RMTN-ROCKY MTN DIVISION', '19 Rocky Mountain Div', '248345', 'MM-RMTN-MISC', '71 Misc Rocky Mountain ', 'john.byars@martinmarietta.com;eddie.olvia@martinmarietta.com;Preston.Kunkel@martinmarietta.com;Jeremey.Marrs@martinmarietta.com')
		, ('245393', 'MM-CEM-CEMENT DIVISION', '20 Cement Division', '248376', 'MM-CEM-TX-TEXAS DISTRICT', '61 Texas Dist CEM (TXI) ', 'stefanie.gaines@martinmarietta.com;Bridget.Hurst@martinmarietta.com;sunni.christon@martinmarietta.com;Ruth.Dahl@martinmarietta.com')
		, ('245393', 'MM-CEM-CEMENT DIVISION', '20 Cement Division', '248377', 'MM-CEM-MISC-MISC DISTRICT', '63 Misc CEM (TXI)', 'stefanie.gaines@martinmarrietta.com')
		, ('214983', 'MM-MAG-MAGNESIA SPECIALTIES', '95 Magnesia Spec', '244535', 'MM-MAG-MAG SPEC-CHEM', '82 Mag Spec-Chemicals', 'Susan.Wrzesinski@martinmarietta.com')
		, ('214983', 'MM-MAG-MAGNESIA SPECIALTIES', '95 Magnesia Spec', '244560', 'MM-MAG-MAG SPEC-LIME', '83 Mag Spec - Lime & Stone', 'Ronnie.Constable@martinmarietta.com')
		, ('214983', 'MM-MAG-MAGNESIA SPECIALTIES', '95 Magnesia Spec', '244609', 'MM-MAG-MAG SPEC-SPEC DIST', '95 Mag Spec - Dist', 'Susan.Wrzesinski@martinmarietta.com')
		, ('140007', 'MM-CORPORATE', '99 Corporate', '216602', 'MM-CORP-SALS', '99 Salisbury Shop', 'james.grissett@martinmarrietta.com;Cindy.Ridenhour@martinmarietta.com')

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