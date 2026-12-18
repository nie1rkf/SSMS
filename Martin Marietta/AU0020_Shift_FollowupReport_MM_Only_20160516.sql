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
VALUES	('140000', 'MM-MA-MID ATLANTIC DIVISION', '02 Mid Atlantic', '217125', 'MM-MA-VA-VIRGINIA DIST', '10 Virginia Dist', 'thomas.greslick@martinmarrietta.com;carlton.brady@martinmarietta.com')
		, ('140000', 'MM-MA-MID ATLANTIC DIVISION', '02 Mid Atlantic', '', 'None found', '20 East Carolina', 'christopher.kearnes@martinmarrietta.com;carlton.brady@martinmarietta.com')
		, ('140000', 'MM-MA-MID ATLANTIC DIVISION', '02 Mid Atlantic', '217280', 'MM-MA-MA-MID ATLANTIC DIST', '25 Mid Atlantic', 'Matt.bates@martinmarrietta.com')
		, ('140000', 'MM-MA-MID ATLANTIC DIVISION', '02 Mid Atlantic', '', 'none found', '30 West Carolina  ', 'james.grissett@martinmarrietta.com;carlton.brady@martinmarietta.com')
		, ('140000', 'MM-MA-MID ATLANTIC DIVISION', '02 Mid Atlantic', '217121', 'MM-MA-CW-CAROLINA W CHARLOTTE', '40 Carolina West Charlotte', 'Kevin.barnes@martinmarietta.com;carlton.brady@martinmarietta.com')
		, ('140000', 'MM-MA-MID ATLANTIC DIVISION', '02 Mid Atlantic', '233089', 'MM-MA-SC-S CAROLINA DIST', '52 South Carolina', 'Kevin.barnes@martinmarietta.com;carlton.brady@martinmarietta.com')
		, ('140000', 'MM-MA-MID ATLANTIC DIVISION', '02 Mid Atlantic', '217119', 'MM-MA-RD-RALEIGH DIST', 'Raleigh Dist', 'carlton.brady@martinmarietta.com;christopher.kearnes@martinmarrietta.com')
		, ('140000', 'MM-MA-MID ATLANTIC DIVISION', '02 Mid Atlantic', '217120', 'MM-MA-GRD-GREENSBORO DIST', 'Greensboro Dist (GRD)', 'james.grissett@martinmarrietta.com;carlton.brady@martinmarietta.com')
		, ('140001', 'MM-ME-MID EAST DIVISION', '03 Mideast', '217126', 'MM-ME-IN-INDIANA DISTRICT', '11 Indiana', 'jeff.mcintosh@martinmarietta.com')
		, ('140001', 'MM-ME-MID EAST DIVISION', '03 Mideast', '217128', 'MM-ME-MISC MIDEAST (MISC)', '65 Misc Mideast', 'jenifer.lehman@martinmarietta.com')
		, ('140001', 'MM-ME-MID EAST DIVISION', '03 Mideast', '217127', 'MM-ME-OH-OHIO DISTRICT', '66 Ohio', 'jenifer.lehman@martinmarietta.com')
		, ('140002', 'MM-SE-SOUTHEAST DIVISION', '05 Southeast', '217130', 'MM-SE-SOUTH GEORGIA (SGA)', '51 South Georgia', 'joe.davis@martinmarrietta.com;carlton.brady@martinmarietta.com;lola.falowo@martinmarietta.com')
		, ('140002', 'MM-SE-SOUTHEAST DIVISION', '05 Southeast', '217131', 'MM-SE-OFFSHORE DISTRICT', '74 Offshore', 'tim.hurst@martinmarrietta.com;carlton.brady@martinmarietta.com;lola.falowo@martinmarietta.com')
		, ('140002', 'MM-SE-SOUTHEAST DIVISION', '05 Southeast', '217133', 'MM-SE-NORTH GEORGIA DISTRICT', '53 North Georgia', 'dina.mccreadie@martinmarrietta.com;lola.falowo@martinmarietta.com;carlton.brady@martinmarietta.com')
		, ('140002', 'MM-SE-SOUTHEAST DIVISION', '05 Southeast', '217134', 'MM-SE-ALABAMA DISTRICT', '72 Alabama', 'allen.owen@martinmarrietta.com;carlton.brady@martinmarietta.com;lola.falowo@martinmarietta.com')
		, ('140002', 'MM-SE-SOUTHEAST DIVISION', '05 Southeast', '218351', 'MM-SE-MISC SE DISTRICT', '50 Misc Southeast', 'carlton.brady@martinmarietta.com;lola.falowo@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '', 'none found', '43 South Metro', 'Jonathan.sirmon@martinmarietta.com;chad.savoy@martinmarietta.com;Jess Gandy@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '140004', 'MM-SW-NTXOK-N TX/OKLAHOMA DIST', '58 N TX/ OK Dist AGG (TXI)', 'tina.giles@martinmariettta.com;Stephanie Duran@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '217290', 'MM-SW-SAD-SAN ANTONIO DISTRICT', '55 San Antonio (some RM)', 'anna.waller@martinmarietta.com;Blaine.Gibson@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '217291', 'MM-SW-HD-HOUSTON DISTRICT', '56 Houston Dist', 'diana.carias@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '217292', 'MM-SW-STX-SOUTH TX DISTRICT', '57 South Texas Dist.', 'adam.Hult@Martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '217300', 'MM-SW-AR-ARKANSAS DISTRICT', '78 Ark Dist (Some RM) AGG (TXI)  S & G', 'tonya.White@martinmarietta.com;Jeff.Cross@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '217301', 'MM-SW-AR-SW TRANSPORTATION', '59 SW Transportation', 'adam.Hult@Martinmarietta.com;Jorge.Medina@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '218354', 'MM-SW-MISC SW DIV DISTRICT', '54 Misc SW Div Dist', 'anna.waller@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '233088', 'MM-SW-RM REGION', '45 SW RM Region (TXI)', 'Jess Gandy@martinmarietta.com;Michelle.Betts@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '248330', 'MM-SW-NE-NERM', '42 Northeast Dist (RM) NE NERM (TXI)', 'Danny.Snyder@martinmarietta.com;Cecelia.Beck@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '248331', 'MM-SW-DFW-NTRM DISTRICT', '41 DFW DIST (RM) NTRM (TXI)', 'Jess Gandy@martinmarietta.com;Michelle.Betts@martinmarietta.com;Mark.Moore@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '248333', 'MM-SW-NE-ETRM', '42 Northeast Dist (RM) NE ETRM (TXI)', 'Danny.Snyder@martinmarietta.com;Cecelia.Beck@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '248334', 'MM-SW-LARM', '42 Northeast Dist (RM) NE LARM (TXI RM) NE ARK (TXI RM)', 'Eddie.Lindsey@martinmarrietta.com;Cecelia.Beck@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '248337', 'MM-SW-CTRM', '43 South Metro MCRM (TXI)', 'Stacey.Carrales@martinmarietta.com;Jess Gandy@martinmarietta.com;Jonathan.sirmon@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '248338', 'MM-SW-CTL-SERM', '44 Central SouthEast SERM (TXI) MCRM (TXI)', 'Ruth.Dahl@martinmarietta.com;Jess Gandy@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '255986', 'SW-MCRM-54463-BELTON RM-P7', 'Belton Rm-P7', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '255987', 'SW-MCRM-54470-BELECRETE RM-P36', 'Belecrete Rm-P36', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '255988', 'SW-MCRM-54450-BUFFALO RM-P30', 'Buffalo Rm-P30', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '255989', 'SW-MCRM-54442-CLEBURNE-P1', 'Cleburne-P1', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '255990', 'SW-MCRM-54449-CLIFTON RM-P14', 'Clifton Rm-P14', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '255991', 'SW-MCRM-54447-CORSICANA DT-P27', 'Corsicana Dt-P27', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '255992', 'SW-MCRM-54451-ENNIS RM-P20', 'Ennis Rm-P20', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '255993', 'SW-MCRM-54440-EUREKA RM-P31', 'Eureka Rm-P31', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '255994', 'SW-MCRM-54453-FAIRFIELD RM-P29', 'Fairfield Rm-P29', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '255995', 'SW-MCRM-54467-FORT HOOD RM-P16', 'Fort Hood Rm-P16', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '255996', 'SW-MCRM-54464-GATESVILLE-P21', 'Gatesville-P21', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '255997', 'SW-MCRM-54446-GROESBECK RM-P8', 'Groesbeck Rm-P8', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '255998', 'SW-MCRM-54448-HILLSBORO RM-P22', 'Hillsboro Rm-P22', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '255999', 'SW-MCRM-54462-KEMPNER RM-P6', 'Kempner Rm-P6', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256000', 'SW-MCRM-54469-KILLEEN S RM-P34', 'Killeen S Rm-P34', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256001', 'SW-MCRM-54465-KILLEEN RM-P23', 'Killeen Rm-P23', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256002', 'SW-MCRM-54468-LAMPASAS RM-P25', 'Lampasas Rm-P25', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256003', 'SW-MCRM-54452-MEXIA RM-P28', 'Mexia Rm-P28', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256004', 'SW-MCRM-54454-MIDLOTHIAN-P32', 'Midlothian-P32', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256005', 'SW-MCRM-54455-RAILPORT PLT-P33', 'Railport Plt-P33', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256006', 'SW-MCRM-54466-TEMPLE RM-P24', 'Temple Rm-P24', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256007', 'SW-MCRM-54471-FLEET MAINT', 'Fleet Maint', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256008', 'SW-MCRM-54018-MID-CENTRAL RM', 'Mid-Central Rm', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256009', 'SW-MCRM-54339-RECLAMATION PLNT', 'Reclamation Plnt', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256010', 'SW-MCRM-54441-MISC DISTRICT', 'Misc  District', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256011', 'SW-MCRM-54445-GHOLSON RM-P5', 'Gholson Rm-P5', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256012', 'SW-MCRM-54457-PLANT MAINT N', 'Plant Maint N', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256013', 'SW-MCRM-54458-CEMENT DELIVRY N', 'Cement Delivery N', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256014', 'SW-MCRM-54459-RM-DELIVERY N', 'Rm-Delivery N', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256015', 'SW-MCRM-54460-QC NORTH', 'QC North', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256016', 'SW-MCRM-54461-DISPATCH NORTH', 'Dispatch North', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256017', 'SW-MCRM-54472-PLANT MAINT S', 'Plant Maint S', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256018', 'SW-MCRM-54473-CEMENT DELVRY S', 'Cement Delivery S', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256019', 'SW-MCRM-54474-RM DELIVERY S', 'Rm Delivery S', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256020', 'SW-MCRM-54475-QC SOUTH', 'QC South', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256021', 'SW-MCRM-54476-DISPATCH SOUTH', 'Dispatch South', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256022', 'SW-MCRM-54443-WHITNEY-P3', 'Whitney-P3', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256023', 'SW-MCRM-54456-LAKE WHITNEY', 'Lake Whitney', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256024', 'SW-MCRM-54444-WOODWAY-P4', 'Woodway-P4', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256025', 'SW-MCRM-54722-DIST 39-US ELIM', 'Dist 39-Us Elim', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256026', 'SW-MCRM-54723-DST39-NONUS ELIM', 'Dst39-Nonus Elim', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256027', 'SW-MCRM-54724-DIVISION-CO 82', 'Division-Co 82', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256028', 'SW-MCRM-54918-DIST 41-AGG', 'Dist 41-Agg', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256029', 'SW-MCRM-54919-DIST 41 NON AGG', 'Dist 41 Non Agg', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140005', 'MM-SW-SOUTHWEST DIVISION', '10 Southwest', '256037', 'MM-SW-MIDCENTRAL READY MIX', '39 Mid Central Ready Mix ', 'Ruth.Dahl@martinmarietta.com;Terry.Doyle@martinmarietta.com;andrew.Elizarraraz@martinmarietta.com')
		, ('140007', 'MM-CORPORATE', '99 Corporate', '216602', 'MM-CORP-SALS', '99 Salisbury Shop', 'Cindy.Ridenhour@martinmarietta.com')
		, ('140010', 'MM-MW-MID WEST DIVISION', '08 Midwest', '', 'None found', '60 Southern Iowa', 'Shondra.mclaughlin@martinmarietta.com;thomas.nelson@martinmarritta.com;Dale.Hittle@martinmarietta.com')
		, ('140010', 'MM-MW-MID WEST DIVISION', '08 Midwest', '217135', 'MM-MW-MISC', '85 Misc Midwest', 'thomas.nelson@martinmarritta.com;Stacy.Olberding@martinmarietta.com;Shondra.mclaughlin@martinmarietta.com')
		, ('140010', 'MM-MW-MID WEST DIVISION', '08 Midwest', '217295', 'MM-MW-ALDEN DISTRICT', '80 Alden', 'Stacy.Olberding@martinmarietta.com;Shondra.mclaughlin@martinmarietta.com;thomas.nelson@martinmarritta.com')
		, ('140010', 'MM-MW-MID WEST DIVISION', '08 Midwest', '217296', 'MM-MW-DES MOINES DISTRICT', '81 Des Moines', 'Dale.Hittle@martinmarietta.com;thomas.nelson@martinmarritta.com;Shondra.mclaughlin@martinmarietta.com')
		, ('140010', 'MM-MW-MID WEST DIVISION', '08 Midwest', '233087', 'MM-MW-KANSAS CITY DISTRICT', '88 Kansas City', 'David.Blues@martinmarietta.com;thomas.nelson@martinmarritta.com;Shondra.mclaughlin@martinmarietta.com')
		, ('214983', 'MM-MAG-MAGNESIA SPECIALTIES', '95 Magnesia Spec', '244535', 'MM-MAG-MAG SPEC-CHEM', '82 Mag Spec-Chemicals', 'Susan.Wrzesinski@martinmarietta.com')
		, ('214983', 'MM-MAG-MAGNESIA SPECIALTIES', '95 Magnesia Spec', '244560', 'MM-MAG-MAG SPEC-LIME', '83 Mag Spec - Lime & Stone', 'Karen.Emch@martinmarietta.com')
		, ('214983', 'MM-MAG-MAGNESIA SPECIALTIES', '95 Magnesia Spec', '244609', 'MM-MAG-MAG SPEC-SPEC DIST', '95 Mag Spec - Dist', 'Susan.Wrzesinski@martinmarietta.com')
		, ('223832', 'MM-RMTN-ROCKY MTN DIVISION', '18 Rocky Mountain Div', '248342', 'MM-RMTN-RMTN AGG', '68 Rocky Mountain Agg.', 'john.byars@martinmarietta.com;kevin.Gilbert@martinMarietta.com')
		, ('223832', 'MM-RMTN-ROCKY MTN DIVISION', '19 Rocky Mountain Div', '248343', 'MM-RMTN-RMTN ASP', '69 Rocky Mountain Asphalt/Paving', 'eddie.olvia@martinmarietta.com;john.byars@martinmarietta.com')
		, ('223832', 'MM-RMTN-ROCKY MTN DIVISION', '19 Rocky Mountain Div', '248344', 'MM-RMTN-RMTN (RM)', '70 Rocky Mountain  (RM)', 'jane.andrews@martinmarietta.com;john.byars@martinmarietta.com')
		, ('223832', 'MM-RMTN-ROCKY MTN DIVISION', '19 Rocky Mountain Div', '248345', 'MM-RMTN-MISC', '71 Misc Rocky Mountain ', 'eddie.olvia@martinmarietta.com;john.byars@martinmarietta.com')
		, ('245393', 'MM-CEM-CEMENT DIVISION', '20 Cement Division', '248376', 'MM-CEM-TX-TEXAS DISTRICT', '61 Texas Dist CEM (TXI) ', 'Bridget.Hurst@martinmarietta.com;sunni.christon@martinmarietta.com;stefanie.gaines@martinmarietta.com;Ruth.Dahl@martinmarietta.com;stefanie.gaines@martinmarrietta.com')
		, ('245393', 'MM-CEM-CEMENT DIVISION', '20 Cement Division', '248377', 'MM-CEM-MISC-MISC DISTRICT', '63 Misc CEM (TXI)', 'stefanie.gaines@martinmarrietta.com')

--select * 
--FROM #TBL_TEMP
--WHERE NAV_DIST_NO <> ''
----and NAV_DIV_NO = '140010'
--order by MM_DIV_NAME, MM_DIST_NAME

INSERT INTO #TBL_FINAL
	SELECT	NAV_DIV_NO		
			, NAV_DIV_NAME	
			, MM_DIV_NAME	
			, NAV_DIST_NO	
			, NAV_DIST_NAME	
			, MM_DIST_NAME	
			, EMAIL
			, STUFF((	SELECT ',' + ORG_ID
						FROM dbo.EXM_CustomerHierarchy3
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
order by MM_DIV_NAME, MM_DIST_NAME_LIST