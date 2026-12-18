IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	BU		VARCHAR(20)
	, BU_Name	VARCHAR(100)
)
INSERT INTO #TBL_TEMP
SELECT DISTINCT BU, BU_Name
FROM
(
SELECT '80107' as BU, 'MMM Canada' as BU_Name UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '28101', 'Petersburg, Ky Gravel' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '16478', 'Capital - Ready Mix' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '46366', 'Shamrock S&G' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54004', 'Houston District' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '54464', 'Gatesville Ready Mix - P21' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '11001', 'Alabama District' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '20101', 'Perry Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '27003', 'Kansas City Dist OH' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '54917', 'Westside Equipment Shop' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '54303', 'Melendy Yard' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54341', 'Hunter Transfers' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '54325', 'Genoa Yard' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54004', 'Houston District' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54444', 'Woodway Ready Mix -P4' UNION ALL
SELECT '54805', 'South Texas Port #2' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '99055', 'Legal' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '54222', 'Bedrock Sand & Gravel' UNION ALL
SELECT '54055', 'Northeast District OH' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '54941', 'CTRM - Plant Maintenance' UNION ALL
SELECT '16313', 'Fountain Sand & Gravel' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '54038', 'Misc SERM OH' UNION ALL
SELECT '54611', 'Texarkana Bldg Materials' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '14515', 'NERM/AR Fleet Maintenance' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '99004', 'Operations' UNION ALL
SELECT '59905', 'WV Unloading-North' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '99904', 'Electrical' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '99004', 'Operations' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '16408', 'Castle Rock Ready Mix -Co 2' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '21310', 'Six Mile Quarry' UNION ALL
SELECT '54937', 'NTRM Plant Maintenance' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '46502', 'Apple Grove S & G' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '44311', 'Reidsville Quarry' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16014', 'Rocky Mtn Asphalt/Paving Dist' UNION ALL
SELECT '16014', 'Rocky Mtn Asphalt/Paving Dist' UNION ALL
SELECT '54627', 'NTRM QC' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54659', 'Bryan Independence R/M' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '54236', 'Rio Medina Ready Mix co 29' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54569', 'Garfield S&G' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '14513', 'Dierks Portable R/M Plant' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '54232', 'Helotes' UNION ALL
SELECT '54204', 'Highway 211 Quarry' UNION ALL
SELECT '54232', 'Helotes' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '53203', 'Chattanooga Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '54699', 'Silsbee R/M' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '16020', 'Rocky Mtn Ready Mix District' UNION ALL
SELECT '27202', 'Ottawa Quarry - New' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '54726', 'CTRM QC' UNION ALL
SELECT '29702', 'Jena Aggregates' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '16305', 'Riverbend Sand & Gravel' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '57113', 'Louisa Yard' UNION ALL
SELECT '54137', 'CTRM - Mid Central Fleet Maint' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54005', 'South Texas District' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54204', 'Highway 211 Quarry' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16808', 'Portable Recycle 18' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '26315', 'Earlham Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '46210', 'Troy Gravel' UNION ALL
SELECT '51219', 'Berkeley Quarry Dragline' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '20412', 'Port Canaveral Terminal' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '46603', 'Woodville - MGO' UNION ALL
SELECT '54937', 'NTRM Plant Maintenance' UNION ALL
SELECT '54620', 'Spangler Road R/M' UNION ALL
SELECT '54557', 'Miller Yard Rail Terminal' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '59905', 'WV Unloading-North' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '55101', 'Milford Quarry - Utah' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '16321', 'Spec Agg Asphalt Plant' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54454', 'Midlothian Ready Mix - P32' UNION ALL
SELECT '16808', 'Portable Recycle 18' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '59906', 'Fleeting-W Virginia' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '46214', 'Spring Valley Cook Rd S&G' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '44002', 'Charlotte District' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '14504', 'Mena R/M' UNION ALL
SELECT '14511', 'NERM/AR Plant Maintenance' UNION ALL
SELECT '54631', 'Wintergreen R/M' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16481', 'Rand Retail Yard' UNION ALL
SELECT '16335', 'Valmont Ready Mix' UNION ALL
SELECT '16305', 'Riverbend Sand & Gravel' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54521', 'Midlothian Yard' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '54627', 'NTRM QC' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16318', 'Gordon Pecos Asphalt Plant' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '46360', 'E-Town Sand & Gravel' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '20401', 'Tampa Yard' UNION ALL
SELECT '26003', 'Des Moines District OH' UNION ALL
SELECT '51001', 'South Carolina District' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '26223', 'Ubben Quarry' UNION ALL
SELECT '16471', 'Hwy 85 Asphalt Plant' UNION ALL
SELECT '16014', 'Rocky Mtn Asphalt/Paving Dist' UNION ALL
SELECT '26326', 'Raccoon River Sand' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '44332', 'Carolina West QC' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '44407', 'Denver Quarry' UNION ALL
SELECT '14515', 'NERM/AR Fleet Maintenance' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '16026', 'Northern A&P Indirect' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54569', 'Garfield S&G' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '16413', 'Spec Agg Ready Mix - Co 2' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54634', 'Marshall R/M' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '99055', 'Legal' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '46202', 'Franklin Gravel' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '14050', 'Misc NERM/AR OH' UNION ALL
SELECT '16412', 'Quivas Ready Mix - Co 2' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '16911', 'Southern Area QC' UNION ALL
SELECT '99903', 'Tractor Trailer' UNION ALL
SELECT '99073', 'Info Serv PMO' UNION ALL
SELECT '54714', 'Freeport LNG Portable' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '16912', 'Central Lab QC' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '20401', 'Tampa Yard' UNION ALL
SELECT '54136', 'Serm Fleet Maintenance' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '59905', 'WV Unloading-North' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44227', 'Carolina East QC' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '16020', 'Rocky Mtn Ready Mix District' UNION ALL
SELECT '53203', 'Chattanooga Quarry' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '14204', 'Black Rock Quarry' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '99061', 'Materials - Facilities' UNION ALL
SELECT '54033', 'CTRM Dispatch' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '29702', 'Jena Aggregates' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '11106', 'Maylene Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54941', 'CTRM - Plant Maintenance' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '16911', 'Southern Area QC' UNION ALL
SELECT '99902', 'Engineering' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '16307', 'Ditullio (3Bells) S&G' UNION ALL
SELECT '54445', 'Gholson Ready Mix - P5' UNION ALL
SELECT '54719', 'NERM/AR Dispatch' UNION ALL
SELECT '14515', 'NERM/AR Fleet Maintenance' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '57110', 'Lee Hall Yard' UNION ALL
SELECT '54462', 'Kempner Ready Mix - P6' UNION ALL
SELECT '16396', 'Metro South RM Indirect' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '21310', 'Six Mile Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54055', 'Northeast District OH' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '25103', 'Carmel Sand' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '38001', 'Nebraska Area OH' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '27003', 'Kansas City Dist OH' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44318', 'Salem Stone' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '54077', 'North Texas Cement Area OH' UNION ALL
SELECT '14515', 'NERM/AR Fleet Maintenance' UNION ALL
SELECT '20101', 'Perry Quarry' UNION ALL
SELECT '20101', 'Perry Quarry' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '16327', 'Pueblo Asphalt Plant' UNION ALL
SELECT '38001', 'Nebraska Area OH' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '14001', 'Arkansas District' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54726', 'CTRM QC' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '16316', 'Earth Moving' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '44004', 'Raleigh District' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '44409', 'Matthews Quarry' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '57114', 'VA/MD QC' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '16396', 'Metro South RM Indirect' UNION ALL
SELECT '54078', 'South Texas Cement Area OH' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '58104', 'Pacific Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '99007', 'Natural Resources' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54339', 'Reclamation Plant' UNION ALL
SELECT '54058', 'SW RM Region District' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '26801', 'Alden Portable Plant #1' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '99073', 'Info Serv PMO' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '26101', 'Cedar Rapids Quarry' UNION ALL
SELECT '99054', 'Auditing' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16912', 'Central Lab QC' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54457', 'MCRM Plant Maint. North' UNION ALL
SELECT '26101', 'Cedar Rapids Quarry' UNION ALL
SELECT '54569', 'Garfield S&G' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '54728', 'NERM QC' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '59112', 'Charleston-WV Yard' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '61104', 'Guernsey Quarry' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '44228', 'Wilmington Sand' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '16024', 'Metro RM Indirect' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '54556', 'Dallas Sand Plant' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '16451', 'Drennan Yard' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '54202', 'San Pedro Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '54937', 'NTRM Plant Maintenance' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '54561', 'Dollinger Dist Yard Agg' UNION ALL
SELECT '46210', 'Troy Gravel' UNION ALL
SELECT '46210', 'Troy Gravel' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54454', 'Midlothian Ready Mix - P32' UNION ALL
SELECT '61104', 'Guernsey Quarry' UNION ALL
SELECT '29702', 'Jena Aggregates' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '27003', 'Kansas City Dist OH' UNION ALL
SELECT '25110', 'Waverly Sand' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54738', 'CTM Slurry 210' UNION ALL
SELECT '54717', 'ETRM Dispatch' UNION ALL
SELECT '25106', 'Misc Indiana District' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '16478', 'Capital - Ready Mix' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '26219', 'Alden Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16318', 'Gordon Pecos Asphalt Plant' UNION ALL
SELECT '16321', 'Spec Agg Asphalt Plant' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '34001', 'MN/ND OH' UNION ALL
SELECT '54004', 'Houston District' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '11208', 'Theodore Marine Terminal' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '54134', 'Ctrm Fleet Maintenance' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '25112', 'Kokomo Stone' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '54078', 'South Texas Cement Area OH' UNION ALL
SELECT '16474', 'Indirect Sales Southern RMX' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '31601', 'Glen Burnie - Chemicals' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '57002', 'VA/MD District' UNION ALL
SELECT '54055', 'Northeast District OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '99054', 'Auditing' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '26119', 'Linn County Sand' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '54644', 'Athens R/M' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '16310', 'Taft Sand & Gravel' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '29010', 'Misc LARM OH' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '36401', 'Parkville Mine - New' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '16408', 'Castle Rock Ready Mix -Co 2' UNION ALL
SELECT '29722', 'Cheniere Portable R/M' UNION ALL
SELECT '54005', 'South Texas District' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '14050', 'Misc NERM/AR OH' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '54046', 'Misc NERM OH' UNION ALL
SELECT '55101', 'Milford Quarry - Utah' UNION ALL
SELECT '54079', 'NTX Dist Office - TXI' UNION ALL
SELECT '55101', 'Milford Quarry - Utah' UNION ALL
SELECT '44004', 'Raleigh District' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '54134', 'Ctrm Fleet Maintenance' UNION ALL
SELECT '54632', 'Denton R/M' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '44311', 'Reidsville Quarry' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '44004', 'Raleigh District' UNION ALL
SELECT '16318', 'Gordon Pecos Asphalt Plant' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '44327', 'East Alamance Quarry' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '54917', 'Westside Equipment Shop' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '26326', 'Raccoon River Sand' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '54619', 'Euless R/M' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '14001', 'Arkansas District' UNION ALL
SELECT '44227', 'Carolina East QC' UNION ALL
SELECT '44216', 'Fuquay Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '16468', 'Red Canyon Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '21317', 'Newton Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '29751', 'Larm Fleet Maintenance' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '99055', 'Legal' UNION ALL
SELECT '29720', 'Bossier City R/M' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '16020', 'Rocky Mtn Ready Mix District' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '20301', 'Panama City Yard' UNION ALL
SELECT '54134', 'Ctrm Fleet Maintenance' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '44002', 'Charlotte District' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54797', 'SERM - Cement Delivery' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '99004', 'Operations' UNION ALL
SELECT '46214', 'Spring Valley Cook Rd S&G' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '51301', 'Rock Hill Quarry' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '29751', 'Larm Fleet Maintenance' UNION ALL
SELECT '27003', 'Kansas City Dist OH' UNION ALL
SELECT '44315', 'Asheboro Quarry' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '99055', 'Legal' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '29010', 'Misc LARM OH' UNION ALL
SELECT '47501', 'Washita Quarry' UNION ALL
SELECT '54451', 'Ennis Ready Mix - P20' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54055', 'Northeast District OH' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '54561', 'Dollinger Dist Yard Agg' UNION ALL
SELECT '87101', 'Bahama Rock-Aggregates-Nonpost' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '53203', 'Chattanooga Quarry' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '29753', 'LARM Dispatch' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '57114', 'VA/MD QC' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '54054', 'DFW District OH' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '46603', 'Woodville - MGO' UNION ALL
SELECT '44003', 'Greensboro District' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '26904', 'Alden Shop' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '16454', 'Rock-N-Rail' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '20402', 'Jacksonville Marine Terminal' UNION ALL
SELECT '29010', 'Misc LARM OH' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '44003', 'Greensboro District' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '29718', 'Shreveport R/M' UNION ALL
SELECT '16305', 'Riverbend Sand & Gravel' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '47101', 'Hugo Quarry' UNION ALL
SELECT '38104', 'Springfield Quarry-Co 2' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '21311', 'Paulding Quarry' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '61104', 'Guernsey Quarry' UNION ALL
SELECT '11106', 'Maylene Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '54741', 'ETRM Plant Maintenance' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '29702', 'Jena Aggregates' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '54046', 'Misc NERM OH' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54004', 'Houston District' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54640', 'N Tyler R/M' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '44004', 'Raleigh District' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54753', 'NTRM Aggregate Fleet' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '16454', 'Rock-N-Rail' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '57110', 'Lee Hall Yard' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '20412', 'Port Canaveral Terminal' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '16912', 'Central Lab QC' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '44314', 'Thomasville Quarry' UNION ALL
SELECT '44314', 'Thomasville Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '44807', 'Greensboro Portable Plt' UNION ALL
SELECT '44809', 'Greensboro Drilling Crew' UNION ALL
SELECT '54636', 'Longview R/M' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '44216', 'Fuquay Quarry' UNION ALL
SELECT '44403', 'Bakers Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '44311', 'Reidsville Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54136', 'Serm Fleet Maintenance' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '26261', 'Voss Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54953', 'SERM Plant Maintenance' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '29004', 'Offshore Area' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54035', 'Misc CTRM Mid Central OH' UNION ALL
SELECT '20101', 'Perry Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '25108', 'Noblesville Sand' UNION ALL
SELECT '47001', 'Oklahoma Area Office' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '29712', 'Monroe Ready Mix' UNION ALL
SELECT '54077', 'North Texas Cement Area OH' UNION ALL
SELECT '99061', 'Materials - Facilities' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '16007', 'Quivas Metro Office' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '99069', 'HR Management Associates' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54219', 'Black Spur Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54212', 'Kirby Ready Mix #8 Co 29' UNION ALL
SELECT '54442', 'Cleburne Ready Mix - P1' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54937', 'NTRM Plant Maintenance' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '54176', 'SERM Dispatch' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '54033', 'CTRM Dispatch' UNION ALL
SELECT '54203', 'Poteet Sand' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54038', 'Misc SERM OH' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '54736', 'Katy Cement Terminal' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16911', 'Southern Area QC' UNION ALL
SELECT '16308', 'Greeley 35th Sand & Gravel' UNION ALL
SELECT '16308', 'Greeley 35th Sand & Gravel' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '16347', 'Greeley 35th Ready Mix' UNION ALL
SELECT '54078', 'South Texas Cement Area OH' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '44004', 'Raleigh District' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '26219', 'Alden Quarry' UNION ALL
SELECT '21317', 'Newton Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54557', 'Miller Yard Rail Terminal' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54135', 'SARM Fleet Maintenance' UNION ALL
SELECT '54629', 'Roanoke R/M' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '55101', 'Milford Quarry - Utah' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '16026', 'Northern A&P Indirect' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '16911', 'Southern Area QC' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '54742', 'CTM Main Location -  215' UNION ALL
SELECT '26325', 'Saylorville Sand' UNION ALL
SELECT '29722', 'Cheniere Portable R/M' UNION ALL
SELECT '99013', 'MM Technical Lab' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '54458', 'MCRM Cement Delivery North' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54419', 'Koontz McCombs Pit' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54404', 'Gregory Yard' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54303', 'Melendy Yard' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54322', 'Houston Non-Agg' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54472', 'MCRM Plant Maint. South' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54033', 'CTRM Dispatch' UNION ALL
SELECT '51215', 'Loamy Sand & Gravel' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '61104', 'Guernsey Quarry' UNION ALL
SELECT '54645', 'Mabank R/M' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46207', 'Phillipsburg Quarry' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '54671', 'San Marcos R/M' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '54453', 'Fairfield Ready Mix - P29' UNION ALL
SELECT '54447', 'Corsicana DT Ready Mix - P27' UNION ALL
SELECT '54136', 'Serm Fleet Maintenance' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54627', 'NTRM QC' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '26326', 'Raccoon River Sand' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '99095', 'Mag Spec OH' UNION ALL
SELECT '99015', 'Capital Budgets' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54466', 'Temple Ready Mix - P24' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '51215', 'Loamy Sand & Gravel' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '46366', 'Shamrock S&G' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '54222', 'Bedrock Sand & Gravel' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '54033', 'CTRM Dispatch' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '54901', 'San Antonio Elect Shop' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54754', 'NTRM Concrete Recycling' UNION ALL
SELECT '16911', 'Southern Area QC' UNION ALL
SELECT '57106', 'Anderson Creek Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54219', 'Black Spur Quarry' UNION ALL
SELECT '47102', 'Idabel Quarry' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '58104', 'Pacific Quarry' UNION ALL
SELECT '26229', 'Misc Alden District' UNION ALL
SELECT '16318', 'Gordon Pecos Asphalt Plant' UNION ALL
SELECT '16316', 'Earth Moving' UNION ALL
SELECT '54456', 'MCRM Fleet Maint. North' UNION ALL
SELECT '99052', 'Information Services' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16909', 'Northern Area QC' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '54642', 'Jacksonville R/M' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54902', 'Houston Shop' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54202', 'San Pedro Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '54038', 'Misc SERM OH' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '25106', 'Misc Indiana District' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '26101', 'Cedar Rapids Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16014', 'Rocky Mtn Asphalt/Paving Dist' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54005', 'South Texas District' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '26904', 'Alden Shop' UNION ALL
SELECT '16313', 'Fountain Sand & Gravel' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '44311', 'Reidsville Quarry' UNION ALL
SELECT '61104', 'Guernsey Quarry' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '46502', 'Apple Grove S & G' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '54232', 'Helotes' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '46209', 'Cedarville Quarry' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54564', 'Tin Top S&G' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '26003', 'Des Moines District OH' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16014', 'Rocky Mtn Asphalt/Paving Dist' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '26806', 'Alden Portable Sand' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '29010', 'Misc LARM OH' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '54236', 'Rio Medina Ready Mix co 29' UNION ALL
SELECT '16313', 'Fountain Sand & Gravel' UNION ALL
SELECT '16321', 'Spec Agg Asphalt Plant' UNION ALL
SELECT '54456', 'MCRM Fleet Maint. North' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '99013', 'MM Technical Lab' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '25103', 'Carmel Sand' UNION ALL
SELECT '44407', 'Denver Quarry' UNION ALL
SELECT '44404', 'Bessemer City Quarry' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '51215', 'Loamy Sand & Gravel' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '44002', 'Charlotte District' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16807', 'Portable Recycle 2' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54038', 'Misc SERM OH' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '20101', 'Perry Quarry' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '53301', 'Memphis Rail Yard' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54341', 'Hunter Transfers' UNION ALL
SELECT '54693', 'Gilmer R/M' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '25108', 'Noblesville Sand' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '44318', 'Salem Stone' UNION ALL
SELECT '47101', 'Hugo Quarry' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '54624', 'Richardson R/M' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '59117', 'New Martinsville Yard' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54339', 'Reclamation Plant' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '27003', 'Kansas City Dist OH' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '26301', 'Misc Des Moines District' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16378', 'Titan - CCCI' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54902', 'Houston Shop' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54219', 'Black Spur Quarry' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '20302', 'Pensacola Marine Terminal' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '21218', 'Morgan County' UNION ALL
SELECT '14001', 'Arkansas District' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '51215', 'Loamy Sand & Gravel' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '99061', 'Materials - Facilities' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '54614', 'Lawnwood R/M #12' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '44304', 'American Stone' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '26219', 'Alden Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '99054', 'Auditing' UNION ALL
SELECT '21215', 'Wentworth Yard' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '57002', 'VA/MD District' UNION ALL
SELECT '26326', 'Raccoon River Sand' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16911', 'Southern Area QC' UNION ALL
SELECT '26308', 'East Winterset Quarry' UNION ALL
SELECT '46603', 'Woodville - MGO' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '47501', 'Washita Quarry' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54227', 'OConnor Ready Mix #11 Co 29' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '54004', 'Houston District' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16316', 'Earth Moving' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16308', 'Greeley 35th Sand & Gravel' UNION ALL
SELECT '47501', 'Washita Quarry' UNION ALL
SELECT '14204', 'Black Rock Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '21311', 'Paulding Quarry' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '44004', 'Raleigh District' UNION ALL
SELECT '57106', 'Anderson Creek Quarry' UNION ALL
SELECT '57106', 'Anderson Creek Quarry' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '46203', 'Misc Ohio Dist-Dayton' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '44807', 'Greensboro Portable Plt' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '58104', 'Pacific Quarry' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '44304', 'American Stone' UNION ALL
SELECT '55101', 'Milford Quarry - Utah' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '54054', 'DFW District OH' UNION ALL
SELECT '46361', 'E-Town Top Soil' UNION ALL
SELECT '46209', 'Cedarville Quarry' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '99058', 'Materials - Treasury' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '15301', 'Riverside CMT - Oro Grande' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '31102', 'Boonsboro Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '44004', 'Raleigh District' UNION ALL
SELECT '25806', 'S. Indianapolis Topsoil' UNION ALL
SELECT '14001', 'Arkansas District' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '44003', 'Greensboro District' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '20101', 'Perry Quarry' UNION ALL
SELECT '20101', 'Perry Quarry' UNION ALL
SELECT '99058', 'Materials - Treasury' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54341', 'Hunter Transfers' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '16030', 'Metro Maintenance' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '54718', 'NERM Dispatch' UNION ALL
SELECT '54692', 'Red River Depot R/M' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '44002', 'Charlotte District' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '47001', 'Oklahoma Area Office' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '46502', 'Apple Grove S & G' UNION ALL
SELECT '51301', 'Rock Hill Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '59117', 'New Martinsville Yard' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '26257', 'Pedersen Quarry' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '54041', 'Beaumont Orleans R/M TXI' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '99052', 'Information Services' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '26320', 'Marshalltown Sand' UNION ALL
SELECT '54133', 'Nerm Fleet Maintenance' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '29746', 'LARM QC' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '54056', 'South Metro District OH' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54054', 'DFW District OH' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54683', 'Mt Pleasant R/M' UNION ALL
SELECT '54734', 'Beaumont Cement Terminal' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '51301', 'Rock Hill Quarry' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '26137', 'Misc So Iowa District' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '16477', 'Capital Asphalt Plant' UNION ALL
SELECT '54558', 'Katy Aggregate Terminal' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '26905', 'Des Moines Shop' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54668', 'Green R/M' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '44403', 'Bakers Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54054', 'DFW District OH' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '99007', 'Natural Resources' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '16322', 'Greeley 35th Asphalt Plant' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '26301', 'Misc Des Moines District' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16412', 'Quivas Ready Mix - Co 2' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '54077', 'North Texas Cement Area OH' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '44222', 'Castle Hayne Yard' UNION ALL
SELECT '16307', 'Ditullio (3Bells) S&G' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '54714', 'Freeport LNG Portable' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '99056', 'Materials Finance' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '16316', 'Earth Moving' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '54805', 'South Texas Port #2' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54220', 'Black Spur Asphalt' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '54203', 'Poteet Sand' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '54634', 'Marshall R/M' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16466', 'Penrose Sand and Gravel' UNION ALL
SELECT '16466', 'Penrose Sand and Gravel' UNION ALL
SELECT '99902', 'Engineering' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '44332', 'Carolina West QC' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54134', 'Ctrm Fleet Maintenance' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '21003', 'North Georgia District' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '16370', 'Gordon Yard' UNION ALL
SELECT '54203', 'Poteet Sand' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54953', 'SERM Plant Maintenance' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54569', 'Garfield S&G' UNION ALL
SELECT '29705', 'Alexandria R/M' UNION ALL
SELECT '54444', 'Woodway Ready Mix -P4' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '54132', 'Etrm Fleet Maintenance' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '26229', 'Misc Alden District' UNION ALL
SELECT '26004', 'Alden District' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '16310', 'Taft Sand & Gravel' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '54510', 'Corsicana Yard' UNION ALL
SELECT '54077', 'North Texas Cement Area OH' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '54612', 'Celina R/M' UNION ALL
SELECT '99073', 'Info Serv PMO' UNION ALL
SELECT '44216', 'Fuquay Quarry' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '44222', 'Castle Hayne Yard' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '16020', 'Rocky Mtn Ready Mix District' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '99902', 'Engineering' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '46205', 'Xenia Gravel' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '54473', 'MCRM Cement Delivery South' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '25103', 'Carmel Sand' UNION ALL
SELECT '51215', 'Loamy Sand & Gravel' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '99068', 'Business Alliance and Solution' UNION ALL
SELECT '44002', 'Charlotte District' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '21003', 'North Georgia District' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '54901', 'San Antonio Elect Shop' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '57106', 'Anderson Creek Quarry' UNION ALL
SELECT '36401', 'Parkville Mine - New' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54445', 'Gholson Ready Mix - P5' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '54038', 'Misc SERM OH' UNION ALL
SELECT '14122', 'Maumelle Ready Mix' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54057', 'Misc Central/SE District OH' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54465', 'Killeen Ready Mix - P23' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '11106', 'Maylene Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '27202', 'Ottawa Quarry - New' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '46214', 'Spring Valley Cook Rd S&G' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '26229', 'Misc Alden District' UNION ALL
SELECT '26003', 'Des Moines District OH' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '99069', 'HR Management Associates' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '61104', 'Guernsey Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16466', 'Penrose Sand and Gravel' UNION ALL
SELECT '16911', 'Southern Area QC' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '21215', 'Wentworth Yard' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '29703', 'Perryville Aggregates' UNION ALL
SELECT '44004', 'Raleigh District' UNION ALL
SELECT '54556', 'Dallas Sand Plant' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '16316', 'Earth Moving' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '54761', 'Astec 52' UNION ALL
SELECT '25106', 'Misc Indiana District' UNION ALL
SELECT '54339', 'Reclamation Plant' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54232', 'Helotes' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '21003', 'North Georgia District' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '25802', 'Indiana Recycling #2' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '16376', 'Picadilly - CCCI' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54456', 'MCRM Fleet Maint. North' UNION ALL
SELECT '54232', 'Helotes' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54690', 'Atlanta R/M' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '25112', 'Kokomo Stone' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '21311', 'Paulding Quarry' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '99052', 'Information Services' UNION ALL
SELECT '21202', 'Hinesville Yard' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '16335', 'Valmont Ready Mix' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54078', 'South Texas Cement Area OH' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '54953', 'SERM Plant Maintenance' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '54943', 'NERM - Plant Maintenance' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '29701', 'Woodworth Aggregates' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '51215', 'Loamy Sand & Gravel' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '44805', 'Greensboro Grading Crew' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '27202', 'Ottawa Quarry - New' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16468', 'Red Canyon Quarry' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54941', 'CTRM - Plant Maintenance' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '46007', 'Mag Spec Lime OH' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '99059', 'Materials - Investor Relations' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '58104', 'Pacific Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '54458', 'MCRM Cement Delivery North' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '54415', 'Robstown Yard' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '99061', 'Materials - Facilities' UNION ALL
SELECT '46205', 'Xenia Gravel' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '51001', 'South Carolina District' UNION ALL
SELECT '54458', 'MCRM Cement Delivery North' UNION ALL
SELECT '54457', 'MCRM Plant Maint. North' UNION ALL
SELECT '44407', 'Denver Quarry' UNION ALL
SELECT '54005', 'South Texas District' UNION ALL
SELECT '27202', 'Ottawa Quarry - New' UNION ALL
SELECT '16909', 'Northern Area QC' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16323', 'Taft Asphalt Plant' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '16322', 'Greeley 35th Asphalt Plant' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '44318', 'Salem Stone' UNION ALL
SELECT '54611', 'Texarkana Bldg Materials' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '16474', 'Indirect Sales Southern RMX' UNION ALL
SELECT '16474', 'Indirect Sales Southern RMX' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16349', 'Rigden Ready Mix' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '54004', 'Houston District' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '46360', 'E-Town Sand & Gravel' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54331', 'New Caney Yard' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '16302', 'Cottonwood Sand & Gravel' UNION ALL
SELECT '54175', 'CTRM Mid Central Dispatch' UNION ALL
SELECT '54203', 'Poteet Sand' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54753', 'NTRM Aggregate Fleet' UNION ALL
SELECT '44205', 'Rocky Point Quarry' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '21002', 'South Georgia District' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16321', 'Spec Agg Asphalt Plant' UNION ALL
SELECT '99054', 'Auditing' UNION ALL
SELECT '26904', 'Alden Shop' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '44216', 'Fuquay Quarry' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '46209', 'Cedarville Quarry' UNION ALL
SELECT '26135', 'New Harvey Sand' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '21310', 'Six Mile Quarry' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '16470', 'Hwy 85 - Ready Mix' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '26229', 'Misc Alden District' UNION ALL
SELECT '54055', 'Northeast District OH' UNION ALL
SELECT '99054', 'Auditing' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '54057', 'Misc Central/SE District OH' UNION ALL
SELECT '54451', 'Ennis Ready Mix - P20' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '16378', 'Titan - CCCI' UNION ALL
SELECT '54447', 'Corsicana DT Ready Mix - P27' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '54202', 'San Pedro Quarry' UNION ALL
SELECT '54691', 'Texarkana R/M' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '54064', 'CTM District OH' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '27202', 'Ottawa Quarry - New' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '54064', 'CTM District OH' UNION ALL
SELECT '25103', 'Carmel Sand' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '16305', 'Riverbend Sand & Gravel' UNION ALL
SELECT '54694', 'Orange R/M' UNION ALL
SELECT '54220', 'Black Spur Asphalt' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54901', 'San Antonio Elect Shop' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '46366', 'Shamrock S&G' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '16305', 'Riverbend Sand & Gravel' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '99007', 'Natural Resources' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '21003', 'North Georgia District' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '54754', 'NTRM Concrete Recycling' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '26315', 'Earlham Quarry' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '59112', 'Charleston-WV Yard' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '26101', 'Cedar Rapids Quarry' UNION ALL
SELECT '46360', 'E-Town Sand & Gravel' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54471', 'MCRM Fleet Maint. South' UNION ALL
SELECT '54416', 'Millett Yard' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54443', 'Whitney Ready Mix -P3' UNION ALL
SELECT '44318', 'Salem Stone' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54736', 'Katy Cement Terminal' UNION ALL
SELECT '54233', 'Hondo' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54405', 'Laredo Yard' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '44409', 'Matthews Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '51001', 'South Carolina District' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '57115', 'VA/MD Portable Plant' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '29720', 'Bossier City R/M' UNION ALL
SELECT '16909', 'Northern Area QC' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54524', 'Chambers 175' UNION ALL
SELECT '16302', 'Cottonwood Sand & Gravel' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '54415', 'Robstown Yard' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '54917', 'Westside Equipment Shop' UNION ALL
SELECT '54132', 'Etrm Fleet Maintenance' UNION ALL
SELECT '16310', 'Taft Sand & Gravel' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '54622', 'Corinth St Batch' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '54055', 'Northeast District OH' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '29010', 'Misc LARM OH' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '54404', 'Gregory Yard' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '16302', 'Cottonwood Sand & Gravel' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '59110', 'Misc W Virginia Area' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '44311', 'Reidsville Quarry' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '46203', 'Misc Ohio Dist-Dayton' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '54628', 'Rowlett R/M' UNION ALL
SELECT '44227', 'Carolina East QC' UNION ALL
SELECT '16451', 'Drennan Yard' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '54633', 'Terrell R/M Plant 155' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '54054', 'DFW District OH' UNION ALL
SELECT '54133', 'Nerm Fleet Maintenance' UNION ALL
SELECT '16308', 'Greeley 35th Sand & Gravel' UNION ALL
SELECT '44314', 'Thomasville Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '21317', 'Newton Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54736', 'Katy Cement Terminal' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16327', 'Pueblo Asphalt Plant' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '54236', 'Rio Medina Ready Mix co 29' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '27003', 'Kansas City Dist OH' UNION ALL
SELECT '14512', 'NERM/AR Quality Control' UNION ALL
SELECT '26905', 'Des Moines Shop' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44402', 'Kannapolis Quarry' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '29010', 'Misc LARM OH' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16310', 'Taft Sand & Gravel' UNION ALL
SELECT '54564', 'Tin Top S&G' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '54628', 'Rowlett R/M' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '16345', 'Rock Creek Ready Mix' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '99015', 'Capital Budgets' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54463', 'Belton Ready Mix -P7' UNION ALL
SELECT '54901', 'San Antonio Elect Shop' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54901', 'San Antonio Elect Shop' UNION ALL
SELECT '44222', 'Castle Hayne Yard' UNION ALL
SELECT '16409', 'Chambers Ready Mix - Co 2' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54058', 'SW RM Region District' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54626', 'Camey R/M' UNION ALL
SELECT '16302', 'Cottonwood Sand & Gravel' UNION ALL
SELECT '54017', 'San Antonio Office RM' UNION ALL
SELECT '54220', 'Black Spur Asphalt' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16812', 'PC Portable Plant 8' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54416', 'Millett Yard' UNION ALL
SELECT '36401', 'Parkville Mine - New' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16308', 'Greeley 35th Sand & Gravel' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '16305', 'Riverbend Sand & Gravel' UNION ALL
SELECT '54220', 'Black Spur Asphalt' UNION ALL
SELECT '54726', 'CTRM QC' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '26313', 'Ferguson Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '51215', 'Loamy Sand & Gravel' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '99073', 'Info Serv PMO' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16027', 'Southern A&P Indirect' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '14106', 'Jacksonville, AR R/M' UNION ALL
SELECT '54688', 'Greenville R/M' UNION ALL
SELECT '54734', 'Beaumont Cement Terminal' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '21002', 'South Georgia District' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '54411', 'Jerico Pit' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54714', 'Freeport LNG Portable' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54627', 'NTRM QC' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54341', 'Hunter Transfers' UNION ALL
SELECT '26320', 'Marshalltown Sand' UNION ALL
SELECT '51215', 'Loamy Sand & Gravel' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '14115', 'Lawson Ready Mix' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '14110', 'Benton Ready Mix' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '29010', 'Misc LARM OH' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '14515', 'NERM/AR Fleet Maintenance' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '16468', 'Red Canyon Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '16912', 'Central Lab QC' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54624', 'Richardson R/M' UNION ALL
SELECT '54717', 'ETRM Dispatch' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '26003', 'Des Moines District OH' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54046', 'Misc NERM OH' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '26315', 'Earlham Quarry' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '46207', 'Phillipsburg Quarry' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '44002', 'Charlotte District' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '46207', 'Phillipsburg Quarry' UNION ALL
SELECT '21306', 'Auburn-GA Quarry' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '44304', 'American Stone' UNION ALL
SELECT '54625', 'Lewisville R/M' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '16808', 'Portable Recycle 18' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '26229', 'Misc Alden District' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '21310', 'Six Mile Quarry' UNION ALL
SELECT '46603', 'Woodville - MGO' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '54466', 'Temple Ready Mix - P24' UNION ALL
SELECT '99055', 'Legal' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '53203', 'Chattanooga Quarry' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54222', 'Bedrock Sand & Gravel' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '16026', 'Northern A&P Indirect' UNION ALL
SELECT '16909', 'Northern Area QC' UNION ALL
SELECT '16008', 'Northern Office' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '44403', 'Bakers Quarry' UNION ALL
SELECT '99068', 'Business Alliance and Solution' UNION ALL
SELECT '54736', 'Katy Cement Terminal' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54054', 'DFW District OH' UNION ALL
SELECT '54055', 'Northeast District OH' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '99010', 'Maintenance Services' UNION ALL
SELECT '99054', 'Auditing' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '99007', 'Natural Resources' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '26136', 'Reasnor Sand' UNION ALL
SELECT '51215', 'Loamy Sand & Gravel' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '54619', 'Euless R/M' UNION ALL
SELECT '46361', 'E-Town Top Soil' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '16912', 'Central Lab QC' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '99058', 'Materials - Treasury' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54619', 'Euless R/M' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '54017', 'San Antonio Office RM' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54415', 'Robstown Yard' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54202', 'San Pedro Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '54202', 'San Pedro Quarry' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54302', 'Arcola Yard' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '44403', 'Bakers Quarry' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '16307', 'Ditullio (3Bells) S&G' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '47902', 'Rail Car Repair Shop' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '29917', 'LARM Plant Maintenance' UNION ALL
SELECT '16302', 'Cottonwood Sand & Gravel' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '47101', 'Hugo Quarry' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '16014', 'Rocky Mtn Asphalt/Paving Dist' UNION ALL
SELECT '44318', 'Salem Stone' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '99061', 'Materials - Facilities' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '99007', 'Natural Resources' UNION ALL
SELECT '20302', 'Pensacola Marine Terminal' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '54805', 'South Texas Port #2' UNION ALL
SELECT '44302', 'Maiden Quarry' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '57110', 'Lee Hall Yard' UNION ALL
SELECT '99011', 'Strategy & Development' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '16347', 'Greeley 35th Ready Mix' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '11208', 'Theodore Marine Terminal' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54635', 'Longview Cherokee R/M' UNION ALL
SELECT '46360', 'E-Town Sand & Gravel' UNION ALL
SELECT '21002', 'South Georgia District' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '46214', 'Spring Valley Cook Rd S&G' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '54564', 'Tin Top S&G' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '14204', 'Black Rock Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54004', 'Houston District' UNION ALL
SELECT '54564', 'Tin Top S&G' UNION ALL
SELECT '54698', 'Port Arthur R/M' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '27202', 'Ottawa Quarry - New' UNION ALL
SELECT '54638', 'Carthage R/M' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '57002', 'VA/MD District' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '25106', 'Misc Indiana District' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54626', 'Camey R/M' UNION ALL
SELECT '51218', 'South Carolina Maintenance Cre' UNION ALL
SELECT '54133', 'Nerm Fleet Maintenance' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '14204', 'Black Rock Quarry' UNION ALL
SELECT '44304', 'American Stone' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '36401', 'Parkville Mine - New' UNION ALL
SELECT '55101', 'Milford Quarry - Utah' UNION ALL
SELECT '54613', 'Mckinney Ready Mix' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '44003', 'Greensboro District' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '54080', 'GMS - TXI' UNION ALL
SELECT '26905', 'Des Moines Shop' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '54055', 'Northeast District OH' UNION ALL
SELECT '26325', 'Saylorville Sand' UNION ALL
SELECT '61104', 'Guernsey Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54008', 'Southwest Transportation' UNION ALL
SELECT '54668', 'Green R/M' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '16027', 'Southern A&P Indirect' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54917', 'Westside Equipment Shop' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54224', 'San Antonio Stone Lab' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '54339', 'Reclamation Plant' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '47101', 'Hugo Quarry' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54901', 'San Antonio Elect Shop' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54450', 'Buffalo Ready Mix - P30' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16454', 'Rock-N-Rail' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '99056', 'Materials Finance' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54135', 'SARM Fleet Maintenance' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '25110', 'Waverly Sand' UNION ALL
SELECT '54132', 'Etrm Fleet Maintenance' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '26101', 'Cedar Rapids Quarry' UNION ALL
SELECT '25106', 'Misc Indiana District' UNION ALL
SELECT '16470', 'Hwy 85 - Ready Mix' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '16024', 'Metro RM Indirect' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '26229', 'Misc Alden District' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '44403', 'Bakers Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54135', 'SARM Fleet Maintenance' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '26219', 'Alden Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44409', 'Matthews Quarry' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '25103', 'Carmel Sand' UNION ALL
SELECT '46603', 'Woodville - MGO' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '46205', 'Xenia Gravel' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54132', 'Etrm Fleet Maintenance' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '14204', 'Black Rock Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '25110', 'Waverly Sand' UNION ALL
SELECT '26004', 'Alden District' UNION ALL
SELECT '26325', 'Saylorville Sand' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '16027', 'Southern A&P Indirect' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '51301', 'Rock Hill Quarry' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '61104', 'Guernsey Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '26004', 'Alden District' UNION ALL
SELECT '44227', 'Carolina East QC' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54132', 'Etrm Fleet Maintenance' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54472', 'MCRM Plant Maint. South' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54937', 'NTRM Plant Maintenance' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '99051', 'Martin Marietta Corp Aircraft' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '54456', 'MCRM Fleet Maint. North' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '29917', 'LARM Plant Maintenance' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '99903', 'Tractor Trailer' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '29751', 'Larm Fleet Maintenance' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '29740', 'LARM - Central Cement Delivery' UNION ALL
SELECT '27202', 'Ottawa Quarry - New' UNION ALL
SELECT '54633', 'Terrell R/M Plant 155' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54554', 'Celina Aggregates' UNION ALL
SELECT '53203', 'Chattanooga Quarry' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '53203', 'Chattanooga Quarry' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '25103', 'Carmel Sand' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '44311', 'Reidsville Quarry' UNION ALL
SELECT '26320', 'Marshalltown Sand' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '29703', 'Perryville Aggregates' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54695', 'Beaumont Dollinger R/M' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '54219', 'Black Spur Quarry' UNION ALL
SELECT '44304', 'American Stone' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '99902', 'Engineering' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '44332', 'Carolina West QC' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '14505', 'Magnolia Ark R/M' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '57106', 'Anderson Creek Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '54656', 'Huntsville R/M' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '21218', 'Morgan County' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '54622', 'Corinth St Batch' UNION ALL
SELECT '16468', 'Red Canyon Quarry' UNION ALL
SELECT '25003', 'Mideast Div OH' UNION ALL
SELECT '25105', 'Belmont Sand' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '20101', 'Perry Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '44315', 'Asheboro Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '27805', 'Kansas Core Crew' UNION ALL
SELECT '44318', 'Salem Stone' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '46360', 'E-Town Sand & Gravel' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54233', 'Hondo' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54219', 'Black Spur Quarry' UNION ALL
SELECT '44804', 'Matthews Concrete Recycling' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '54660', 'Spicewood R/M' UNION ALL
SELECT '54672', 'Round Rock R/M' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '99095', 'Mag Spec OH' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '21003', 'North Georgia District' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '21311', 'Paulding Quarry' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '57106', 'Anderson Creek Quarry' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '46007', 'Mag Spec Lime OH' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '16316', 'Earth Moving' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '51301', 'Rock Hill Quarry' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '20401', 'Tampa Yard' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54953', 'SERM Plant Maintenance' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54210', 'Beckmann Ready Mix #3 Co 29' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54134', 'Ctrm Fleet Maintenance' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '16030', 'Metro Maintenance' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54444', 'Woodway Ready Mix -P4' UNION ALL
SELECT '54612', 'Celina R/M' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54222', 'Bedrock Sand & Gravel' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54419', 'Koontz McCombs Pit' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '54134', 'Ctrm Fleet Maintenance' UNION ALL
SELECT '16024', 'Metro RM Indirect' UNION ALL
SELECT '54764', 'NTRM Waste Management' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '54668', 'Green R/M' UNION ALL
SELECT '54672', 'Round Rock R/M' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '21215', 'Wentworth Yard' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16475', 'Indirect Ops Southern RMX' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16412', 'Quivas Ready Mix - Co 2' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '46207', 'Phillipsburg Quarry' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '25802', 'Indiana Recycling #2' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '36401', 'Parkville Mine - New' UNION ALL
SELECT '26315', 'Earlham Quarry' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '99069', 'HR Management Associates' UNION ALL
SELECT '57106', 'Anderson Creek Quarry' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '21310', 'Six Mile Quarry' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '16471', 'Hwy 85 Asphalt Plant' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '99007', 'Natural Resources' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '29746', 'LARM QC' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54630', 'Lake June R/M' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '61104', 'Guernsey Quarry' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54691', 'Texarkana R/M' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '26229', 'Misc Alden District' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '44403', 'Bakers Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54569', 'Garfield S&G' UNION ALL
SELECT '44216', 'Fuquay Quarry' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '25105', 'Belmont Sand' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '21215', 'Wentworth Yard' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '16024', 'Metro RM Indirect' UNION ALL
SELECT '53203', 'Chattanooga Quarry' UNION ALL
SELECT '14204', 'Black Rock Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '26801', 'Alden Portable Plant #1' UNION ALL
SELECT '16024', 'Metro RM Indirect' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '54132', 'Etrm Fleet Maintenance' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '58104', 'Pacific Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '16909', 'Northern Area QC' UNION ALL
SELECT '54473', 'MCRM Cement Delivery South' UNION ALL
SELECT '26135', 'New Harvey Sand' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '47501', 'Washita Quarry' UNION ALL
SELECT '54467', 'Fort Hood Ready Mix - P16' UNION ALL
SELECT '54224', 'San Antonio Stone Lab' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54471', 'MCRM Fleet Maint. South' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '44311', 'Reidsville Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '46209', 'Cedarville Quarry' UNION ALL
SELECT '44311', 'Reidsville Quarry' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54232', 'Helotes' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '99902', 'Engineering' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '54626', 'Camey R/M' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16466', 'Penrose Sand and Gravel' UNION ALL
SELECT '16466', 'Penrose Sand and Gravel' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54227', 'OConnor Ready Mix #11 Co 29' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '31102', 'Boonsboro Quarry' UNION ALL
SELECT '44407', 'Denver Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54033', 'CTRM Dispatch' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '54469', 'Killeen South Ready Mix - P34' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '54653', 'Canton R/M' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '44203', 'Franklin Quarry' UNION ALL
SELECT '54661', 'Leander R/M' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '36401', 'Parkville Mine - New' UNION ALL
SELECT '54522', 'Tyler Yard' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '61303', 'Laramie Ready Mix' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '46214', 'Spring Valley Cook Rd S&G' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '54754', 'NTRM Concrete Recycling' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '29701', 'Woodworth Aggregates' UNION ALL
SELECT '54456', 'MCRM Fleet Maint. North' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '26257', 'Pedersen Quarry' UNION ALL
SELECT '20402', 'Jacksonville Marine Terminal' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '99904', 'Electrical' UNION ALL
SELECT '26101', 'Cedar Rapids Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '44318', 'Salem Stone' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '16363', 'Dispatch North' UNION ALL
SELECT '54714', 'Freeport LNG Portable' UNION ALL
SELECT '99902', 'Engineering' UNION ALL
SELECT '99904', 'Electrical' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '44315', 'Asheboro Quarry' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '44222', 'Castle Hayne Yard' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '44204', 'Belgrade Quarry' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '51301', 'Rock Hill Quarry' UNION ALL
SELECT '54473', 'MCRM Cement Delivery South' UNION ALL
SELECT '46502', 'Apple Grove S & G' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '25105', 'Belmont Sand' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '25105', 'Belmont Sand' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '16909', 'Northern Area QC' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54134', 'Ctrm Fleet Maintenance' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '99073', 'Info Serv PMO' UNION ALL
SELECT '20406', 'Port Manatee Terminal' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54135', 'SARM Fleet Maintenance' UNION ALL
SELECT '46203', 'Misc Ohio Dist-Dayton' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '54738', 'CTM Slurry 210' UNION ALL
SELECT '28101', 'Petersburg, Ky Gravel' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54600', 'Misc Rail - NTX' UNION ALL
SELECT '29010', 'Misc LARM OH' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '54630', 'Lake June R/M' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '51001', 'South Carolina District' UNION ALL
SELECT '16474', 'Indirect Sales Southern RMX' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '44219', 'Leland Yard' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54135', 'SARM Fleet Maintenance' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '14204', 'Black Rock Quarry' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '16377', 'Brighton - CCCI' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '54622', 'Corinth St Batch' UNION ALL
SELECT '54210', 'Beckmann Ready Mix #3 Co 29' UNION ALL
SELECT '54656', 'Huntsville R/M' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '54233', 'Hondo' UNION ALL
SELECT '16409', 'Chambers Ready Mix - Co 2' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '51219', 'Berkeley Quarry Dragline' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '21311', 'Paulding Quarry' UNION ALL
SELECT '29714', 'Monroe - Bastrop Ready Mix' UNION ALL
SELECT '54630', 'Lake June R/M' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '14001', 'Arkansas District' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '21317', 'Newton Quarry' UNION ALL
SELECT '58104', 'Pacific Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '14511', 'NERM/AR Plant Maintenance' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '36401', 'Parkville Mine - New' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16307', 'Ditullio (3Bells) S&G' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '57002', 'VA/MD District' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '21215', 'Wentworth Yard' UNION ALL
SELECT '25108', 'Noblesville Sand' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '21310', 'Six Mile Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '14204', 'Black Rock Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '99061', 'Materials - Facilities' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '26224', 'Portland Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54136', 'Serm Fleet Maintenance' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '27202', 'Ottawa Quarry - New' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '11106', 'Maylene Quarry' UNION ALL
SELECT '54452', 'Mexia Ready Mix - P28' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '14050', 'Misc NERM/AR OH' UNION ALL
SELECT '26003', 'Des Moines District OH' UNION ALL
SELECT '54718', 'NERM Dispatch' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16313', 'Fountain Sand & Gravel' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '16310', 'Taft Sand & Gravel' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '44318', 'Salem Stone' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54133', 'Nerm Fleet Maintenance' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '26004', 'Alden District' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '99013', 'MM Technical Lab' UNION ALL
SELECT '26217', 'Mason City Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '27003', 'Kansas City Dist OH' UNION ALL
SELECT '54132', 'Etrm Fleet Maintenance' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '21002', 'South Georgia District' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '99007', 'Natural Resources' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '16024', 'Metro RM Indirect' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '47102', 'Idabel Quarry' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '20106', 'Jacksonville Rail Yard' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '54726', 'CTRM QC' UNION ALL
SELECT '27003', 'Kansas City Dist OH' UNION ALL
SELECT '36401', 'Parkville Mine - New' UNION ALL
SELECT '29701', 'Woodworth Aggregates' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '25103', 'Carmel Sand' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '57114', 'VA/MD QC' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '44332', 'Carolina West QC' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '21211', 'Savannah Rail Yard' UNION ALL
SELECT '99904', 'Electrical' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '16026', 'Northern A&P Indirect' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '44004', 'Raleigh District' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '29712', 'Monroe Ready Mix' UNION ALL
SELECT '99052', 'Information Services' UNION ALL
SELECT '44227', 'Carolina East QC' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54559', 'Beaumont Agg' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '54557', 'Miller Yard Rail Terminal' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '57002', 'VA/MD District' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '57115', 'VA/MD Portable Plant' UNION ALL
SELECT '54718', 'NERM Dispatch' UNION ALL
SELECT '31102', 'Boonsboro Quarry' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '26315', 'Earlham Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '26325', 'Saylorville Sand' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '16454', 'Rock-N-Rail' UNION ALL
SELECT '44332', 'Carolina West QC' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '26004', 'Alden District' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16474', 'Indirect Sales Southern RMX' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16347', 'Greeley 35th Ready Mix' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '26905', 'Des Moines Shop' UNION ALL
SELECT '16396', 'Metro South RM Indirect' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '44004', 'Raleigh District' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '58104', 'Pacific Quarry' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '57114', 'VA/MD QC' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '99054', 'Auditing' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '44407', 'Denver Quarry' UNION ALL
SELECT '46502', 'Apple Grove S & G' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '47001', 'Oklahoma Area Office' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '44807', 'Greensboro Portable Plt' UNION ALL
SELECT '26315', 'Earlham Quarry' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54082', 'Gulf Coast Dist Office - TXI' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '99904', 'Electrical' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '54619', 'Euless R/M' UNION ALL
SELECT '47501', 'Washita Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '16027', 'Southern A&P Indirect' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '26905', 'Des Moines Shop' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '21002', 'South Georgia District' UNION ALL
SELECT '16912', 'Central Lab QC' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '54469', 'Killeen South Ready Mix - P34' UNION ALL
SELECT '16305', 'Riverbend Sand & Gravel' UNION ALL
SELECT '16466', 'Penrose Sand and Gravel' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54673', 'ETRM QC' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '44403', 'Bakers Quarry' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '16454', 'Rock-N-Rail' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '99051', 'Martin Marietta Corp Aircraft' UNION ALL
SELECT '99902', 'Engineering' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '54754', 'NTRM Concrete Recycling' UNION ALL
SELECT '44314', 'Thomasville Quarry' UNION ALL
SELECT '36401', 'Parkville Mine - New' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54078', 'South Texas Cement Area OH' UNION ALL
SELECT '26315', 'Earlham Quarry' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '46203', 'Misc Ohio Dist-Dayton' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '99007', 'Natural Resources' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '44805', 'Greensboro Grading Crew' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '54035', 'Misc CTRM Mid Central OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '16310', 'Taft Sand & Gravel' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '21317', 'Newton Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16305', 'Riverbend Sand & Gravel' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '26227', 'Grandgeorge Pit' UNION ALL
SELECT '44003', 'Greensboro District' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '21003', 'North Georgia District' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '21002', 'South Georgia District' UNION ALL
SELECT '16808', 'Portable Recycle 18' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '16024', 'Metro RM Indirect' UNION ALL
SELECT '26904', 'Alden Shop' UNION ALL
SELECT '54078', 'South Texas Cement Area OH' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16030', 'Metro Maintenance' UNION ALL
SELECT '16030', 'Metro Maintenance' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54911', 'Alamo North Texas RR' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '29703', 'Perryville Aggregates' UNION ALL
SELECT '54456', 'MCRM Fleet Maint. North' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '26003', 'Des Moines District OH' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '44002', 'Charlotte District' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '16481', 'Rand Retail Yard' UNION ALL
SELECT '99058', 'Materials - Treasury' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '99902', 'Engineering' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54736', 'Katy Cement Terminal' UNION ALL
SELECT '16302', 'Cottonwood Sand & Gravel' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '59907', 'Boats-Capt Elza' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54661', 'Leander R/M' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '21306', 'Auburn-GA Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '99095', 'Mag Spec OH' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '29703', 'Perryville Aggregates' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '16345', 'Rock Creek Ready Mix' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '44314', 'Thomasville Quarry' UNION ALL
SELECT '54524', 'Chambers 175' UNION ALL
SELECT '54717', 'ETRM Dispatch' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '44004', 'Raleigh District' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '14515', 'NERM/AR Fleet Maintenance' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '54203', 'Poteet Sand' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '16316', 'Earth Moving' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '44304', 'American Stone' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54057', 'Misc Central/SE District OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '26315', 'Earlham Quarry' UNION ALL
SELECT '44332', 'Carolina West QC' UNION ALL
SELECT '47902', 'Rail Car Repair Shop' UNION ALL
SELECT '44327', 'East Alamance Quarry' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '55101', 'Milford Quarry - Utah' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '44403', 'Bakers Quarry' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '26801', 'Alden Portable Plant #1' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '54220', 'Black Spur Asphalt' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '46502', 'Apple Grove S & G' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '44315', 'Asheboro Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16305', 'Riverbend Sand & Gravel' UNION ALL
SELECT '16020', 'Rocky Mtn Ready Mix District' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '26904', 'Alden Shop' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '16472', 'Dispatch Southern RMX' UNION ALL
SELECT '47902', 'Rail Car Repair Shop' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '54077', 'North Texas Cement Area OH' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '20401', 'Tampa Yard' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '16477', 'Capital Asphalt Plant' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '44216', 'Fuquay Quarry' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '16454', 'Rock-N-Rail' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16014', 'Rocky Mtn Asphalt/Paving Dist' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '29010', 'Misc LARM OH' UNION ALL
SELECT '54943', 'NERM - Plant Maintenance' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54056', 'South Metro District OH' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '44315', 'Asheboro Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54082', 'Gulf Coast Dist Office - TXI' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '29751', 'Larm Fleet Maintenance' UNION ALL
SELECT '29712', 'Monroe Ready Mix' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '44311', 'Reidsville Quarry' UNION ALL
SELECT '44219', 'Leland Yard' UNION ALL
SELECT '59116', 'Parkersburg Yard' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '54797', 'SERM - Cement Delivery' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '26101', 'Cedar Rapids Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '44002', 'Charlotte District' UNION ALL
SELECT '14050', 'Misc NERM/AR OH' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '44004', 'Raleigh District' UNION ALL
SELECT '14204', 'Black Rock Quarry' UNION ALL
SELECT '44332', 'Carolina West QC' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54077', 'North Texas Cement Area OH' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '57106', 'Anderson Creek Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '46209', 'Cedarville Quarry' UNION ALL
SELECT '46207', 'Phillipsburg Quarry' UNION ALL
SELECT '99004', 'Operations' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '99050', 'Materials General Admin' UNION ALL
SELECT '54226', 'San Antonio Concrete Lab Co 29' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '99056', 'Materials Finance' UNION ALL
SELECT '21002', 'South Georgia District' UNION ALL
SELECT '16394', 'Northern RM Indirect' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '44318', 'Salem Stone' UNION ALL
SELECT '99013', 'MM Technical Lab' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '51301', 'Rock Hill Quarry' UNION ALL
SELECT '44409', 'Matthews Quarry' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '57002', 'VA/MD District' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '53203', 'Chattanooga Quarry' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '29751', 'Larm Fleet Maintenance' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '47101', 'Hugo Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '14050', 'Misc NERM/AR OH' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16307', 'Ditullio (3Bells) S&G' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54672', 'Round Rock R/M' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54202', 'San Pedro Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54627', 'NTRM QC' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54717', 'ETRM Dispatch' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54405', 'Laredo Yard' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54736', 'Katy Cement Terminal' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '54615', 'Webb Road R/M' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54004', 'Houston District' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '26801', 'Alden Portable Plant #1' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54620', 'Spangler Road R/M' UNION ALL
SELECT '16468', 'Red Canyon Quarry' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '16310', 'Taft Sand & Gravel' UNION ALL
SELECT '16812', 'PC Portable Plant 8' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '16027', 'Southern A&P Indirect' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '54038', 'Misc SERM OH' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16307', 'Ditullio (3Bells) S&G' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54219', 'Black Spur Quarry' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '54064', 'CTM District OH' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '44315', 'Asheboro Quarry' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '16022', 'Northern RM Indirect' UNION ALL
SELECT '16396', 'Metro South RM Indirect' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '54246', 'SARM - Plant Maintenance Co 29' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '99054', 'Auditing' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '11106', 'Maylene Quarry' UNION ALL
SELECT '20101', 'Perry Quarry' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '11106', 'Maylene Quarry' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '11106', 'Maylene Quarry' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '54684', 'Sulphur Springs Loop R/M' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '26219', 'Alden Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54038', 'Misc SERM OH' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '54672', 'Round Rock R/M' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '16316', 'Earth Moving' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '54471', 'MCRM Fleet Maint. South' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '54078', 'South Texas Cement Area OH' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '46601', 'Woodville - Stone' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54797', 'SERM - Cement Delivery' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '99015', 'Capital Budgets' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '38001', 'Nebraska Area OH' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '51219', 'Berkeley Quarry Dragline' UNION ALL
SELECT '57106', 'Anderson Creek Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '29703', 'Perryville Aggregates' UNION ALL
SELECT '29701', 'Woodworth Aggregates' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16014', 'Rocky Mtn Asphalt/Paving Dist' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '51001', 'South Carolina District' UNION ALL
SELECT '14204', 'Black Rock Quarry' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '54233', 'Hondo' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '29746', 'LARM QC' UNION ALL
SELECT '26801', 'Alden Portable Plant #1' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '26004', 'Alden District' UNION ALL
SELECT '54621', 'Hemphill R/M' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54613', 'Mckinney Ready Mix' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '54798', 'SERM - Agg Delivery' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '54017', 'San Antonio Office RM' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '26004', 'Alden District' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16026', 'Northern A&P Indirect' UNION ALL
SELECT '16014', 'Rocky Mtn Asphalt/Paving Dist' UNION ALL
SELECT '14515', 'NERM/AR Fleet Maintenance' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '54055', 'Northeast District OH' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '54781', 'CTRM - Cement Delivery' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '46205', 'Xenia Gravel' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54781', 'CTRM - Cement Delivery' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '51301', 'Rock Hill Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '11106', 'Maylene Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '54554', 'Celina Aggregates' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54805', 'South Texas Port #2' UNION ALL
SELECT '54033', 'CTRM Dispatch' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54668', 'Green R/M' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54210', 'Beckmann Ready Mix #3 Co 29' UNION ALL
SELECT '54804', 'South Texas Port #1' UNION ALL
SELECT '16801', 'Portable Plant 1' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54753', 'NTRM Aggregate Fleet' UNION ALL
SELECT '54219', 'Black Spur Quarry' UNION ALL
SELECT '16812', 'PC Portable Plant 8' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '54304', 'Bender Yard' UNION ALL
SELECT '54917', 'Westside Equipment Shop' UNION ALL
SELECT '16912', 'Central Lab QC' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54233', 'Hondo' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54204', 'Highway 211 Quarry' UNION ALL
SELECT '54202', 'San Pedro Quarry' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '16310', 'Taft Sand & Gravel' UNION ALL
SELECT '16375', 'Arvada - CCCI' UNION ALL
SELECT '54627', 'NTRM QC' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '47501', 'Washita Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54077', 'North Texas Cement Area OH' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16911', 'Southern Area QC' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '54510', 'Corsicana Yard' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '16027', 'Southern A&P Indirect' UNION ALL
SELECT '16027', 'Southern A&P Indirect' UNION ALL
SELECT '54564', 'Tin Top S&G' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '26101', 'Cedar Rapids Quarry' UNION ALL
SELECT '26101', 'Cedar Rapids Quarry' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '51215', 'Loamy Sand & Gravel' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '54753', 'NTRM Aggregate Fleet' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '16454', 'Rock-N-Rail' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '14204', 'Black Rock Quarry' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16468', 'Red Canyon Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '99073', 'Info Serv PMO' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '20101', 'Perry Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54456', 'MCRM Fleet Maint. North' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '54210', 'Beckmann Ready Mix #3 Co 29' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '47501', 'Washita Quarry' UNION ALL
SELECT '44302', 'Maiden Quarry' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '25110', 'Waverly Sand' UNION ALL
SELECT '29751', 'Larm Fleet Maintenance' UNION ALL
SELECT '44402', 'Kannapolis Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54614', 'Lawnwood R/M #12' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '54937', 'NTRM Plant Maintenance' UNION ALL
SELECT '54937', 'NTRM Plant Maintenance' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44318', 'Salem Stone' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '46502', 'Apple Grove S & G' UNION ALL
SELECT '29718', 'Shreveport R/M' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '16472', 'Dispatch Southern RMX' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '44809', 'Greensboro Drilling Crew' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '11001', 'Alabama District' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '25108', 'Noblesville Sand' UNION ALL
SELECT '25112', 'Kokomo Stone' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '16412', 'Quivas Ready Mix - Co 2' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '44002', 'Charlotte District' UNION ALL
SELECT '14050', 'Misc NERM/AR OH' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54627', 'NTRM QC' UNION ALL
SELECT '99051', 'Martin Marietta Corp Aircraft' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54077', 'North Texas Cement Area OH' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '53203', 'Chattanooga Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '59113', 'Institute Yard' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '99902', 'Engineering' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '54729', 'SERM QC' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '16911', 'Southern Area QC' UNION ALL
SELECT '29751', 'Larm Fleet Maintenance' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54325', 'Genoa Yard' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '54620', 'Spangler Road R/M' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54458', 'MCRM Cement Delivery North' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '16912', 'Central Lab QC' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '53203', 'Chattanooga Quarry' UNION ALL
SELECT '26004', 'Alden District' UNION ALL
SELECT '54005', 'South Texas District' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '26219', 'Alden Quarry' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '21002', 'South Georgia District' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '25112', 'Kokomo Stone' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '54741', 'ETRM Plant Maintenance' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '16307', 'Ditullio (3Bells) S&G' UNION ALL
SELECT '29746', 'LARM QC' UNION ALL
SELECT '54055', 'Northeast District OH' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '99004', 'Operations' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '20407', 'Mulberry Yard' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '44204', 'Belgrade Quarry' UNION ALL
SELECT '44204', 'Belgrade Quarry' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '16375', 'Arvada - CCCI' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54303', 'Melendy Yard' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16466', 'Penrose Sand and Gravel' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '26101', 'Cedar Rapids Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '20401', 'Tampa Yard' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54632', 'Denton R/M' UNION ALL
SELECT '47501', 'Washita Quarry' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54656', 'Huntsville R/M' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54630', 'Lake June R/M' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '16022', 'Northern RM Indirect' UNION ALL
SELECT '54204', 'Highway 211 Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54055', 'Northeast District OH' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54033', 'CTRM Dispatch' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '46207', 'Phillipsburg Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '20401', 'Tampa Yard' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '25106', 'Misc Indiana District' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '26135', 'New Harvey Sand' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '16305', 'Riverbend Sand & Gravel' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16022', 'Northern RM Indirect' UNION ALL
SELECT '57106', 'Anderson Creek Quarry' UNION ALL
SELECT '21212', 'Savannah Marine Terminal' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '44805', 'Greensboro Grading Crew' UNION ALL
SELECT '54620', 'Spangler Road R/M' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '44003', 'Greensboro District' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '16363', 'Dispatch North' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '54625', 'Lewisville R/M' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '99902', 'Engineering' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '25106', 'Misc Indiana District' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '29702', 'Jena Aggregates' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '16912', 'Central Lab QC' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '54917', 'Westside Equipment Shop' UNION ALL
SELECT '54064', 'CTM District OH' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '54611', 'Texarkana Bldg Materials' UNION ALL
SELECT '54467', 'Fort Hood Ready Mix - P16' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54176', 'SERM Dispatch' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '51001', 'South Carolina District' UNION ALL
SELECT '16807', 'Portable Recycle 2' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '21211', 'Savannah Rail Yard' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '54554', 'Celina Aggregates' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '54033', 'CTRM Dispatch' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '54056', 'South Metro District OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '26234', 'Harris Quarry' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '16024', 'Metro RM Indirect' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '44315', 'Asheboro Quarry' UNION ALL
SELECT '53301', 'Memphis Rail Yard' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '26315', 'Earlham Quarry' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '99052', 'Information Services' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54204', 'Highway 211 Quarry' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54202', 'San Pedro Quarry' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '26905', 'Des Moines Shop' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54135', 'SARM Fleet Maintenance' UNION ALL
SELECT '54135', 'SARM Fleet Maintenance' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16396', 'Metro South RM Indirect' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '54203', 'Poteet Sand' UNION ALL
SELECT '54033', 'CTRM Dispatch' UNION ALL
SELECT '47101', 'Hugo Quarry' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16409', 'Chambers Ready Mix - Co 2' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54465', 'Killeen Ready Mix - P23' UNION ALL
SELECT '53203', 'Chattanooga Quarry' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '21317', 'Newton Quarry' UNION ALL
SELECT '21218', 'Morgan County' UNION ALL
SELECT '16024', 'Metro RM Indirect' UNION ALL
SELECT '21317', 'Newton Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '16413', 'Spec Agg Ready Mix - Co 2' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54210', 'Beckmann Ready Mix #3 Co 29' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54714', 'Freeport LNG Portable' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54035', 'Misc CTRM Mid Central OH' UNION ALL
SELECT '44409', 'Matthews Quarry' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '99005', 'Agg General Admin' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16911', 'Southern Area QC' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54064', 'CTM District OH' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '54717', 'ETRM Dispatch' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '46214', 'Spring Valley Cook Rd S&G' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '29701', 'Woodworth Aggregates' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '57106', 'Anderson Creek Quarry' UNION ALL
SELECT '16308', 'Greeley 35th Sand & Gravel' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '59110', 'Misc W Virginia Area' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54624', 'Richardson R/M' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '44204', 'Belgrade Quarry' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '21218', 'Morgan County' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54699', 'Silsbee R/M' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '44227', 'Carolina East QC' UNION ALL
SELECT '54917', 'Westside Equipment Shop' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54458', 'MCRM Cement Delivery North' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54054', 'DFW District OH' UNION ALL
SELECT '54673', 'ETRM QC' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '54212', 'Kirby Ready Mix #8 Co 29' UNION ALL
SELECT '54691', 'Texarkana R/M' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '14511', 'NERM/AR Plant Maintenance' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54456', 'MCRM Fleet Maint. North' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54465', 'Killeen Ready Mix - P23' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '54764', 'NTRM Waste Management' UNION ALL
SELECT '54246', 'SARM - Plant Maintenance Co 29' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '14001', 'Arkansas District' UNION ALL
SELECT '29708', 'Jena R/M' UNION ALL
SELECT '54463', 'Belton Ready Mix -P7' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '29713', 'West Monroe Ready Mix' UNION ALL
SELECT '44409', 'Matthews Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '27202', 'Ottawa Quarry - New' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '21211', 'Savannah Rail Yard' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '99015', 'Capital Budgets' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '16027', 'Southern A&P Indirect' UNION ALL
SELECT '16323', 'Taft Asphalt Plant' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '99056', 'Materials Finance' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54631', 'Wintergreen R/M' UNION ALL
SELECT '54781', 'CTRM - Cement Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54212', 'Kirby Ready Mix #8 Co 29' UNION ALL
SELECT '54630', 'Lake June R/M' UNION ALL
SELECT '54714', 'Freeport LNG Portable' UNION ALL
SELECT '54736', 'Katy Cement Terminal' UNION ALL
SELECT '26119', 'Linn County Sand' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '21218', 'Morgan County' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54658', 'Bryan Fountain R/M' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '54641', 'S Tyler R/M' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '99010', 'Maintenance Services' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '44409', 'Matthews Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '26806', 'Alden Portable Sand' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54618', 'Wilmer R/M' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16022', 'Northern RM Indirect' UNION ALL
SELECT '57002', 'VA/MD District' UNION ALL
SELECT '54079', 'NTX Dist Office - TXI' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '99069', 'HR Management Associates' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '99054', 'Auditing' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '26326', 'Raccoon River Sand' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '16375', 'Arvada - CCCI' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '16310', 'Taft Sand & Gravel' UNION ALL
SELECT '54664', 'Georgetown R/M' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '47902', 'Rail Car Repair Shop' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '46205', 'Xenia Gravel' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '26003', 'Des Moines District OH' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '16302', 'Cottonwood Sand & Gravel' UNION ALL
SELECT '16310', 'Taft Sand & Gravel' UNION ALL
SELECT '54232', 'Helotes' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54764', 'NTRM Waste Management' UNION ALL
SELECT '44003', 'Greensboro District' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '46603', 'Woodville - MGO' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '54456', 'MCRM Fleet Maint. North' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '21002', 'South Georgia District' UNION ALL
SELECT '26315', 'Earlham Quarry' UNION ALL
SELECT '21218', 'Morgan County' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54637', 'Henderson R/M' UNION ALL
SELECT '25110', 'Waverly Sand' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '44314', 'Thomasville Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '46358', 'Kellogg Ave Yard' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '54447', 'Corsicana DT Ready Mix - P27' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '44003', 'Greensboro District' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '46205', 'Xenia Gravel' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54937', 'NTRM Plant Maintenance' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '99050', 'Materials General Admin' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '47102', 'Idabel Quarry' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '99004', 'Operations' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '54079', 'NTX Dist Office - TXI' UNION ALL
SELECT '54223', 'Westside #10 Readymix Co 29' UNION ALL
SELECT '54805', 'South Texas Port #2' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '54635', 'Longview Cherokee R/M' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '99061', 'Materials - Facilities' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '29701', 'Woodworth Aggregates' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '47501', 'Washita Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '16014', 'Rocky Mtn Asphalt/Paving Dist' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '29010', 'Misc LARM OH' UNION ALL
SELECT '46210', 'Troy Gravel' UNION ALL
SELECT '54917', 'Westside Equipment Shop' UNION ALL
SELECT '14001', 'Arkansas District' UNION ALL
SELECT '14050', 'Misc NERM/AR OH' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '51215', 'Loamy Sand & Gravel' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '27805', 'Kansas Core Crew' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54663', 'Volente R/M' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '46601', 'Woodville - Stone' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '54005', 'South Texas District' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54682', 'Portable RMX Plant 653' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54953', 'SERM Plant Maintenance' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16321', 'Spec Agg Asphalt Plant' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '61104', 'Guernsey Quarry' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54764', 'NTRM Waste Management' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '16321', 'Spec Agg Asphalt Plant' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54134', 'Ctrm Fleet Maintenance' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '99011', 'Strategy & Development' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '16338', 'Del Camino Ready Mix' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '26119', 'Linn County Sand' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '26136', 'Reasnor Sand' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54227', 'OConnor Ready Mix #11 Co 29' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54033', 'CTRM Dispatch' UNION ALL
SELECT '54204', 'Highway 211 Quarry' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '14050', 'Misc NERM/AR OH' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '26257', 'Pedersen Quarry' UNION ALL
SELECT '16412', 'Quivas Ready Mix - Co 2' UNION ALL
SELECT '54626', 'Camey R/M' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '16912', 'Central Lab QC' UNION ALL
SELECT '54064', 'CTM District OH' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '54691', 'Texarkana R/M' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '16396', 'Metro South RM Indirect' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '54339', 'Reclamation Plant' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '59905', 'WV Unloading-North' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '47118', 'Avard Yard' UNION ALL
SELECT '54625', 'Lewisville R/M' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '58104', 'Pacific Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '21311', 'Paulding Quarry' UNION ALL
SELECT '58104', 'Pacific Quarry' UNION ALL
SELECT '21317', 'Newton Quarry' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '46207', 'Phillipsburg Quarry' UNION ALL
SELECT '25108', 'Noblesville Sand' UNION ALL
SELECT '25113', 'Kokomo Sand' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '57113', 'Louisa Yard' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '14115', 'Lawson Ready Mix' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '11106', 'Maylene Quarry' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '51301', 'Rock Hill Quarry' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '54696', 'Beaumont Florida R/M' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '54721', 'Decatur R/M' UNION ALL
SELECT '54615', 'Webb Road R/M' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '54726', 'CTRM QC' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '14122', 'Maumelle Ready Mix' UNION ALL
SELECT '44216', 'Fuquay Quarry' UNION ALL
SELECT '46366', 'Shamrock S&G' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '11106', 'Maylene Quarry' UNION ALL
SELECT '99010', 'Maintenance Services' UNION ALL
SELECT '21311', 'Paulding Quarry' UNION ALL
SELECT '16030', 'Metro Maintenance' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '25105', 'Belmont Sand' UNION ALL
SELECT '54564', 'Tin Top S&G' UNION ALL
SELECT '54564', 'Tin Top S&G' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '11001', 'Alabama District' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '26320', 'Marshalltown Sand' UNION ALL
SELECT '99013', 'MM Technical Lab' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '99904', 'Electrical' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '16323', 'Taft Asphalt Plant' UNION ALL
SELECT '54614', 'Lawnwood R/M #12' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '16376', 'Picadilly - CCCI' UNION ALL
SELECT '99054', 'Auditing' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54901', 'San Antonio Elect Shop' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '54458', 'MCRM Cement Delivery North' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54558', 'Katy Aggregate Terminal' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '99015', 'Capital Budgets' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '51218', 'South Carolina Maintenance Cre' UNION ALL
SELECT '54005', 'South Texas District' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '36401', 'Parkville Mine - New' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '26219', 'Alden Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '26119', 'Linn County Sand' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '99054', 'Auditing' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '16477', 'Capital Asphalt Plant' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '27202', 'Ottawa Quarry - New' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '16912', 'Central Lab QC' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '99011', 'Strategy & Development' UNION ALL
SELECT '16308', 'Greeley 35th Sand & Gravel' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '26219', 'Alden Quarry' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54717', 'ETRM Dispatch' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16302', 'Cottonwood Sand & Gravel' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '99055', 'Legal' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '99010', 'Maintenance Services' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '54132', 'Etrm Fleet Maintenance' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '16302', 'Cottonwood Sand & Gravel' UNION ALL
SELECT '26801', 'Alden Portable Plant #1' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '44003', 'Greensboro District' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54442', 'Cleburne Ready Mix - P1' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '11202', 'Saraland Yard' UNION ALL
SELECT '47501', 'Washita Quarry' UNION ALL
SELECT '44409', 'Matthews Quarry' UNION ALL
SELECT '46502', 'Apple Grove S & G' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '16026', 'Northern A&P Indirect' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '46203', 'Misc Ohio Dist-Dayton' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '54781', 'CTRM - Cement Delivery' UNION ALL
SELECT '54658', 'Bryan Fountain R/M' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '99902', 'Engineering' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '20101', 'Perry Quarry' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54233', 'Hondo' UNION ALL
SELECT '16305', 'Riverbend Sand & Gravel' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16318', 'Gordon Pecos Asphalt Plant' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54004', 'Houston District' UNION ALL
SELECT '27003', 'Kansas City Dist OH' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54715', 'Freeport PTF Portable' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '16027', 'Southern A&P Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '26119', 'Linn County Sand' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '54615', 'Webb Road R/M' UNION ALL
SELECT '16911', 'Southern Area QC' UNION ALL
SELECT '54647', 'Lufkin R/M' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '99073', 'Info Serv PMO' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '16477', 'Capital Asphalt Plant' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54308', 'Rosenberg Yard' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46203', 'Misc Ohio Dist-Dayton' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '16468', 'Red Canyon Quarry' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54781', 'CTRM - Cement Delivery' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '44314', 'Thomasville Quarry' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '44003', 'Greensboro District' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '25105', 'Belmont Sand' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16363', 'Dispatch North' UNION ALL
SELECT '44315', 'Asheboro Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44301', 'Caldwell Quarry' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '26904', 'Alden Shop' UNION ALL
SELECT '44216', 'Fuquay Quarry' UNION ALL
SELECT '54614', 'Lawnwood R/M #12' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '54672', 'Round Rock R/M' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54411', 'Jerico Pit' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16024', 'Metro RM Indirect' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '54554', 'Celina Aggregates' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '21311', 'Paulding Quarry' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '51211', 'Montague Ave Yard' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '54471', 'MCRM Fleet Maint. South' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '54219', 'Black Spur Quarry' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '26904', 'Alden Shop' UNION ALL
SELECT '87101', 'Bahama Rock-Aggregates-Nonpost' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '51215', 'Loamy Sand & Gravel' UNION ALL
SELECT '16321', 'Spec Agg Asphalt Plant' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '25802', 'Indiana Recycling #2' UNION ALL
SELECT '16339', 'Estes Park Ready Mix' UNION ALL
SELECT '44327', 'East Alamance Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54219', 'Black Spur Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16420', 'Cement Fleet Southern RMX' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '46207', 'Phillipsburg Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54627', 'NTRM QC' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '46203', 'Misc Ohio Dist-Dayton' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '26219', 'Alden Quarry' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '54624', 'Richardson R/M' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54303', 'Melendy Yard' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '11001', 'Alabama District' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '28101', 'Petersburg, Ky Gravel' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '46203', 'Misc Ohio Dist-Dayton' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '54456', 'MCRM Fleet Maint. North' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '26004', 'Alden District' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '21003', 'North Georgia District' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '16396', 'Metro South RM Indirect' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '16472', 'Dispatch Southern RMX' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '44409', 'Matthews Quarry' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '54133', 'Nerm Fleet Maintenance' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '26315', 'Earlham Quarry' UNION ALL
SELECT '54219', 'Black Spur Quarry' UNION ALL
SELECT '54569', 'Garfield S&G' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54661', 'Leander R/M' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54715', 'Freeport PTF Portable' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54805', 'South Texas Port #2' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '54064', 'CTM District OH' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '20409', 'Loughman Yard' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '54054', 'DFW District OH' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54473', 'MCRM Cement Delivery South' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '20409', 'Loughman Yard' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54457', 'MCRM Plant Maint. North' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '54715', 'Freeport PTF Portable' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '44403', 'Bakers Quarry' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '46214', 'Spring Valley Cook Rd S&G' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16454', 'Rock-N-Rail' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '16027', 'Southern A&P Indirect' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '16468', 'Red Canyon Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '16024', 'Metro RM Indirect' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '54135', 'SARM Fleet Maintenance' UNION ALL
SELECT '26219', 'Alden Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '99904', 'Electrical' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '34001', 'MN/ND OH' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '57106', 'Anderson Creek Quarry' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '61104', 'Guernsey Quarry' UNION ALL
SELECT '54222', 'Bedrock Sand & Gravel' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '54630', 'Lake June R/M' UNION ALL
SELECT '54219', 'Black Spur Quarry' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54742', 'CTM Main Location -  215' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '54691', 'Texarkana R/M' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '54046', 'Misc NERM OH' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '54721', 'Decatur R/M' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '61303', 'Laramie Ready Mix' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '54686', 'Paris R/M' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46210', 'Troy Gravel' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '44314', 'Thomasville Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '99010', 'Maintenance Services' UNION ALL
SELECT '44317', 'Misc Greensboro District' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '54640', 'N Tyler R/M' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '16313', 'Fountain Sand & Gravel' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '46360', 'E-Town Sand & Gravel' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '16468', 'Red Canyon Quarry' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16471', 'Hwy 85 Asphalt Plant' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '54202', 'San Pedro Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '14001', 'Arkansas District' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16318', 'Gordon Pecos Asphalt Plant' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54223', 'Westside #10 Readymix Co 29' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '16349', 'Rigden Ready Mix' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '54004', 'Houston District' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '16409', 'Chambers Ready Mix - Co 2' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '21317', 'Newton Quarry' UNION ALL
SELECT '16909', 'Northern Area QC' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54569', 'Garfield S&G' UNION ALL
SELECT '54224', 'San Antonio Stone Lab' UNION ALL
SELECT '20401', 'Tampa Yard' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54696', 'Beaumont Florida R/M' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16302', 'Cottonwood Sand & Gravel' UNION ALL
SELECT '54467', 'Fort Hood Ready Mix - P16' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '54691', 'Texarkana R/M' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '14503', 'Dequeen R/M' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '51215', 'Loamy Sand & Gravel' UNION ALL
SELECT '44409', 'Matthews Quarry' UNION ALL
SELECT '38001', 'Nebraska Area OH' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '54627', 'NTRM QC' UNION ALL
SELECT '54627', 'NTRM QC' UNION ALL
SELECT '54753', 'NTRM Aggregate Fleet' UNION ALL
SELECT '16912', 'Central Lab QC' UNION ALL
SELECT '16912', 'Central Lab QC' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54033', 'CTRM Dispatch' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54632', 'Denton R/M' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54325', 'Genoa Yard' UNION ALL
SELECT '54226', 'San Antonio Concrete Lab Co 29' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '16030', 'Metro Maintenance' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '46366', 'Shamrock S&G' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54461', 'MCRM Dispatch North' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '46007', 'Mag Spec Lime OH' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46207', 'Phillipsburg Quarry' UNION ALL
SELECT '16307', 'Ditullio (3Bells) S&G' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '16420', 'Cement Fleet Southern RMX' UNION ALL
SELECT '27003', 'Kansas City Dist OH' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '25105', 'Belmont Sand' UNION ALL
SELECT '99017', 'Corporate Real Estate Group' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '11106', 'Maylene Quarry' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '25112', 'Kokomo Stone' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '54612', 'Celina R/M' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '54626', 'Camey R/M' UNION ALL
SELECT '44003', 'Greensboro District' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '21211', 'Savannah Rail Yard' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '29753', 'LARM Dispatch' UNION ALL
SELECT '54633', 'Terrell R/M Plant 155' UNION ALL
SELECT '54781', 'CTRM - Cement Delivery' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '16409', 'Chambers Ready Mix - Co 2' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54462', 'Kempner Ready Mix - P6' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '51301', 'Rock Hill Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '26315', 'Earlham Quarry' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54134', 'Ctrm Fleet Maintenance' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '54134', 'Ctrm Fleet Maintenance' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54451', 'Ennis Ready Mix - P20' UNION ALL
SELECT '16026', 'Northern A&P Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '29751', 'Larm Fleet Maintenance' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16468', 'Red Canyon Quarry' UNION ALL
SELECT '54554', 'Celina Aggregates' UNION ALL
SELECT '54719', 'NERM/AR Dispatch' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54457', 'MCRM Plant Maint. North' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '31601', 'Glen Burnie - Chemicals' UNION ALL
SELECT '54620', 'Spangler Road R/M' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '34001', 'MN/ND OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54056', 'South Metro District OH' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '26119', 'Linn County Sand' UNION ALL
SELECT '54204', 'Highway 211 Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '54056', 'South Metro District OH' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54727', 'CTRM Mid Central QC' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '54135', 'SARM Fleet Maintenance' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '25108', 'Noblesville Sand' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '16308', 'Greeley 35th Sand & Gravel' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '16807', 'Portable Recycle 2' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '46209', 'Cedarville Quarry' UNION ALL
SELECT '54302', 'Arcola Yard' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '21211', 'Savannah Rail Yard' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '25113', 'Kokomo Sand' UNION ALL
SELECT '54614', 'Lawnwood R/M #12' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '54761', 'Astec 52' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '54058', 'SW RM Region District' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '54245', 'SARM - Cement Delivery Co 29' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54304', 'Bender Yard' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54738', 'CTM Slurry 210' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '26325', 'Saylorville Sand' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54056', 'South Metro District OH' UNION ALL
SELECT '54614', 'Lawnwood R/M #12' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '16909', 'Northern Area QC' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '99004', 'Operations' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '26904', 'Alden Shop' UNION ALL
SELECT '16322', 'Greeley 35th Asphalt Plant' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54627', 'NTRM QC' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '26801', 'Alden Portable Plant #1' UNION ALL
SELECT '99069', 'HR Management Associates' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '54917', 'Westside Equipment Shop' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54564', 'Tin Top S&G' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '16363', 'Dispatch North' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '46603', 'Woodville - MGO' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '99069', 'HR Management Associates' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '46603', 'Woodville - MGO' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '26904', 'Alden Shop' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '27202', 'Ottawa Quarry - New' UNION ALL
SELECT '25003', 'Mideast Div OH' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '47101', 'Hugo Quarry' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '54698', 'Port Arthur R/M' UNION ALL
SELECT '29720', 'Bossier City R/M' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '44318', 'Salem Stone' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54058', 'SW RM Region District' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '57002', 'VA/MD District' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '61104', 'Guernsey Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '99056', 'Materials Finance' UNION ALL
SELECT '44327', 'East Alamance Quarry' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '57106', 'Anderson Creek Quarry' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16305', 'Riverbend Sand & Gravel' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '16321', 'Spec Agg Asphalt Plant' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54793', 'NERM - Winnsboro' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54639', 'Tyler R/M' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '44314', 'Thomasville Quarry' UNION ALL
SELECT '26905', 'Des Moines Shop' UNION ALL
SELECT '11106', 'Maylene Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '25105', 'Belmont Sand' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '14001', 'Arkansas District' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '27202', 'Ottawa Quarry - New' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16323', 'Taft Asphalt Plant' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16325', 'Fillmore Asphalt Plant' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '54672', 'Round Rock R/M' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '99056', 'Materials Finance' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '21002', 'South Georgia District' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '16468', 'Red Canyon Quarry' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '44803', 'Arrowood Concrete Recycling' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '54629', 'Roanoke R/M' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54624', 'Richardson R/M' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54643', 'Palestine R/M' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54446', 'Groesbeck Ready Mix - P8' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '31102', 'Boonsboro Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '99069', 'HR Management Associates' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '14110', 'Benton Ready Mix' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '16308', 'Greeley 35th Sand & Gravel' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '51301', 'Rock Hill Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '21202', 'Hinesville Yard' UNION ALL
SELECT '54004', 'Houston District' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '44301', 'Caldwell Quarry' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '47101', 'Hugo Quarry' UNION ALL
SELECT '54232', 'Helotes' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '44227', 'Carolina East QC' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '44409', 'Matthews Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '29716', 'Ruston R/M' UNION ALL
SELECT '29751', 'Larm Fleet Maintenance' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '44203', 'Franklin Quarry' UNION ALL
SELECT '20402', 'Jacksonville Marine Terminal' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '29701', 'Woodworth Aggregates' UNION ALL
SELECT '54471', 'MCRM Fleet Maint. South' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '54056', 'South Metro District OH' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54753', 'NTRM Aggregate Fleet' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54005', 'South Texas District' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54456', 'MCRM Fleet Maint. North' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '20412', 'Port Canaveral Terminal' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '44315', 'Asheboro Quarry' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '54560', 'Hwy 87 Dist Yard Agg' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '61104', 'Guernsey Quarry' UNION ALL
SELECT '54612', 'Celina R/M' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '29746', 'LARM QC' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '54627', 'NTRM QC' UNION ALL
SELECT '25106', 'Misc Indiana District' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '29753', 'LARM Dispatch' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '54554', 'Celina Aggregates' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '99011', 'Strategy & Development' UNION ALL
SELECT '54473', 'MCRM Cement Delivery South' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '16022', 'Northern RM Indirect' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '54612', 'Celina R/M' UNION ALL
SELECT '44409', 'Matthews Quarry' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '29720', 'Bossier City R/M' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '26801', 'Alden Portable Plant #1' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '54219', 'Black Spur Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54080', 'GMS - TXI' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '16909', 'Northern Area QC' UNION ALL
SELECT '44403', 'Bakers Quarry' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '57106', 'Anderson Creek Quarry' UNION ALL
SELECT '46209', 'Cedarville Quarry' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54953', 'SERM Plant Maintenance' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '54132', 'Etrm Fleet Maintenance' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '36418', 'Kansas City Stone Yard' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '44318', 'Salem Stone' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54458', 'MCRM Cement Delivery North' UNION ALL
SELECT '54741', 'ETRM Plant Maintenance' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54233', 'Hondo' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '16310', 'Taft Sand & Gravel' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16030', 'Metro Maintenance' UNION ALL
SELECT '54554', 'Celina Aggregates' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '16327', 'Pueblo Asphalt Plant' UNION ALL
SELECT '26004', 'Alden District' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '54077', 'North Texas Cement Area OH' UNION ALL
SELECT '16377', 'Brighton - CCCI' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '54742', 'CTM Main Location -  215' UNION ALL
SELECT '54222', 'Bedrock Sand & Gravel' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54033', 'CTRM Dispatch' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '54689', 'Emory R/M' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '46214', 'Spring Valley Cook Rd S&G' UNION ALL
SELECT '46214', 'Spring Valley Cook Rd S&G' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '44332', 'Carolina West QC' UNION ALL
SELECT '44218', 'Onslow Quarry' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '25105', 'Belmont Sand' UNION ALL
SELECT '54671', 'San Marcos R/M' UNION ALL
SELECT '29705', 'Alexandria R/M' UNION ALL
SELECT '16027', 'Southern A&P Indirect' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '54797', 'SERM - Cement Delivery' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '44315', 'Asheboro Quarry' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '25106', 'Misc Indiana District' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '54736', 'Katy Cement Terminal' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '44314', 'Thomasville Quarry' UNION ALL
SELECT '11001', 'Alabama District' UNION ALL
SELECT '99904', 'Electrical' UNION ALL
SELECT '44308', 'Hickory Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '54175', 'CTRM Mid Central Dispatch' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '26308', 'East Winterset Quarry' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '51219', 'Berkeley Quarry Dragline' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '26219', 'Alden Quarry' UNION ALL
SELECT '54669', 'Bastrop R/M' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '54463', 'Belton Ready Mix -P7' UNION ALL
SELECT '31601', 'Glen Burnie - Chemicals' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16478', 'Capital - Ready Mix' UNION ALL
SELECT '57002', 'VA/MD District' UNION ALL
SELECT '16026', 'Northern A&P Indirect' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '54304', 'Bender Yard' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '20302', 'Pensacola Marine Terminal' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '14205', 'Hatton Quarry' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '16335', 'Valmont Ready Mix' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16009', 'Southern Office' UNION ALL
SELECT '54132', 'Etrm Fleet Maintenance' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '31102', 'Boonsboro Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '26235', 'Mason City Sand' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '54718', 'NERM Dispatch' UNION ALL
SELECT '16302', 'Cottonwood Sand & Gravel' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '54639', 'Tyler R/M' UNION ALL
SELECT '14001', 'Arkansas District' UNION ALL
SELECT '36401', 'Parkville Mine - New' UNION ALL
SELECT '54078', 'South Texas Cement Area OH' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '16468', 'Red Canyon Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54554', 'Celina Aggregates' UNION ALL
SELECT '26801', 'Alden Portable Plant #1' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '54717', 'ETRM Dispatch' UNION ALL
SELECT '47902', 'Rail Car Repair Shop' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '16316', 'Earth Moving' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '21211', 'Savannah Rail Yard' UNION ALL
SELECT '44311', 'Reidsville Quarry' UNION ALL
SELECT '44304', 'American Stone' UNION ALL
SELECT '16394', 'Northern RM Indirect' UNION ALL
SELECT '54717', 'ETRM Dispatch' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '44204', 'Belgrade Quarry' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '21218', 'Morgan County' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54719', 'NERM/AR Dispatch' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '44318', 'Salem Stone' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '87101', 'Bahama Rock-Aggregates-Nonpost' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '54327', 'Mt Belvieu Yard' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54226', 'San Antonio Concrete Lab Co 29' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '44409', 'Matthews Quarry' UNION ALL
SELECT '21306', 'Auburn-GA Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '46360', 'E-Town Sand & Gravel' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '44315', 'Asheboro Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16308', 'Greeley 35th Sand & Gravel' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '44332', 'Carolina West QC' UNION ALL
SELECT '54079', 'NTX Dist Office - TXI' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '16020', 'Rocky Mtn Ready Mix District' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '51301', 'Rock Hill Quarry' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '54937', 'NTRM Plant Maintenance' UNION ALL
SELECT '54134', 'Ctrm Fleet Maintenance' UNION ALL
SELECT '54204', 'Highway 211 Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54222', 'Bedrock Sand & Gravel' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '99068', 'Business Alliance and Solution' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '44002', 'Charlotte District' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '54057', 'Misc Central/SE District OH' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '44317', 'Misc Greensboro District' UNION ALL
SELECT '16316', 'Earth Moving' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54176', 'SERM Dispatch' UNION ALL
SELECT '29703', 'Perryville Aggregates' UNION ALL
SELECT '25106', 'Misc Indiana District' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '54341', 'Hunter Transfers' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54633', 'Terrell R/M Plant 155' UNION ALL
SELECT '99005', 'Agg General Admin' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '47101', 'Hugo Quarry' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '26004', 'Alden District' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '51301', 'Rock Hill Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54620', 'Spangler Road R/M' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '99056', 'Materials Finance' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '46502', 'Apple Grove S & G' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '29010', 'Misc LARM OH' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54232', 'Helotes' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54219', 'Black Spur Quarry' UNION ALL
SELECT '54659', 'Bryan Independence R/M' UNION ALL
SELECT '16454', 'Rock-N-Rail' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '27209', 'Sunflower Qy - Co 61' UNION ALL
SELECT '54134', 'Ctrm Fleet Maintenance' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '58104', 'Pacific Quarry' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '21003', 'North Georgia District' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '16349', 'Rigden Ready Mix' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '44222', 'Castle Hayne Yard' UNION ALL
SELECT '26257', 'Pedersen Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16323', 'Taft Asphalt Plant' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '26219', 'Alden Quarry' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '25003', 'Mideast Div OH' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '54057', 'Misc Central/SE District OH' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '36401', 'Parkville Mine - New' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '21218', 'Morgan County' UNION ALL
SELECT '53203', 'Chattanooga Quarry' UNION ALL
SELECT '26003', 'Des Moines District OH' UNION ALL
SELECT '44002', 'Charlotte District' UNION ALL
SELECT '99902', 'Engineering' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '54669', 'Bastrop R/M' UNION ALL
SELECT '25108', 'Noblesville Sand' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '99901', 'Salisbury Shop' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54045', 'Misc PORT RM OH' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '54727', 'CTRM Mid Central QC' UNION ALL
SELECT '29701', 'Woodworth Aggregates' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '44309', 'Pomona Quarry' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '16905', 'Metro Shop' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '21210', 'Appling Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '54691', 'Texarkana R/M' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '26313', 'Ferguson Quarry' UNION ALL
SELECT '44206', 'Benson Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '26315', 'Earlham Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '54046', 'Misc NERM OH' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '29746', 'LARM QC' UNION ALL
SELECT '51208', 'Cayce Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '26325', 'Saylorville Sand' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '16305', 'Riverbend Sand & Gravel' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54038', 'Misc SERM OH' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '26135', 'New Harvey Sand' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '16364', 'Dispatch Metro' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54005', 'South Texas District' UNION ALL
SELECT '54754', 'NTRM Concrete Recycling' UNION ALL
SELECT '54630', 'Lake June R/M' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54566', 'Webberville' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54664', 'Georgetown R/M' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '29722', 'Cheniere Portable R/M' UNION ALL
SELECT '54663', 'Volente R/M' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '44307', 'Jamestown Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54416', 'Millett Yard' UNION ALL
SELECT '16020', 'Rocky Mtn Ready Mix District' UNION ALL
SELECT '29703', 'Perryville Aggregates' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '99055', 'Legal' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '46209', 'Cedarville Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54805', 'South Texas Port #2' UNION ALL
SELECT '54901', 'San Antonio Elect Shop' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '54231', 'Rio Medina' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '25103', 'Carmel Sand' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '25112', 'Kokomo Stone' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '26001', 'Midwest Division OH' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '46366', 'Shamrock S&G' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16027', 'Southern A&P Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '16452', 'Parkdale Quarry' UNION ALL
SELECT '54218', 'New Braunfels Quarry' UNION ALL
SELECT '54663', 'Volente R/M' UNION ALL
SELECT '54522', 'Tyler Yard' UNION ALL
SELECT '57115', 'VA/MD Portable Plant' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '29705', 'Alexandria R/M' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '54937', 'NTRM Plant Maintenance' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '53203', 'Chattanooga Quarry' UNION ALL
SELECT '54652', 'Wills Point R/M' UNION ALL
SELECT '54471', 'MCRM Fleet Maint. South' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '44809', 'Greensboro Drilling Crew' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54222', 'Bedrock Sand & Gravel' UNION ALL
SELECT '44310', 'Burlington Quarry' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '21205', 'Warrenton Quarry' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46361', 'E-Town Top Soil' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '21003', 'North Georgia District' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '54449', 'Clifton Ready Mix - P14' UNION ALL
SELECT '44004', 'Raleigh District' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '25106', 'Misc Indiana District' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '57112', 'Red Hill Quarry' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '21306', 'Auburn-GA Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '47001', 'Oklahoma Area Office' UNION ALL
SELECT '16308', 'Greeley 35th Sand & Gravel' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '47501', 'Washita Quarry' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '53203', 'Chattanooga Quarry' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54341', 'Hunter Transfers' UNION ALL
SELECT '16302', 'Cottonwood Sand & Gravel' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54056', 'South Metro District OH' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54781', 'CTRM - Cement Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54620', 'Spangler Road R/M' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '26303', 'Malcom Mine' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16468', 'Red Canyon Quarry' UNION ALL
SELECT '26225', 'Dows Quarry' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '54648', 'Nacogdoches R/M' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '46209', 'Cedarville Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54233', 'Hondo' UNION ALL
SELECT '54335', 'NTRM Dispatch' UNION ALL
SELECT '54202', 'San Pedro Quarry' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54203', 'Poteet Sand' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16020', 'Rocky Mtn Ready Mix District' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '44227', 'Carolina East QC' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '54668', 'Green R/M' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '54202', 'San Pedro Quarry' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54805', 'South Texas Port #2' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16313', 'Fountain Sand & Gravel' UNION ALL
SELECT '54621', 'Hemphill R/M' UNION ALL
SELECT '54564', 'Tin Top S&G' UNION ALL
SELECT '54304', 'Bender Yard' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '54341', 'Hunter Transfers' UNION ALL
SELECT '99072', 'Info Serv Software Syst & Supp' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '44805', 'Greensboro Grading Crew' UNION ALL
SELECT '44328', 'Central Rock Quarry' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54136', 'Serm Fleet Maintenance' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '54082', 'Gulf Coast Dist Office - TXI' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54521', 'Midlothian Yard' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16910', 'Metro Area QC' UNION ALL
SELECT '54135', 'SARM Fleet Maintenance' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54246', 'SARM - Plant Maintenance Co 29' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16376', 'Picadilly - CCCI' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '16903', 'RM Truck Shop Metro' UNION ALL
SELECT '54222', 'Bedrock Sand & Gravel' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54331', 'New Caney Yard' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54716', 'Freeport LNG Delivery' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16027', 'Southern A&P Indirect' UNION ALL
SELECT '99071', 'Info Serv Network & Operations' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '54246', 'SARM - Plant Maintenance Co 29' UNION ALL
SELECT '54233', 'Hondo' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '26003', 'Des Moines District OH' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '26315', 'Earlham Quarry' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54226', 'San Antonio Concrete Lab Co 29' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '21002', 'South Georgia District' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '51218', 'South Carolina Maintenance Cre' UNION ALL
SELECT '25103', 'Carmel Sand' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54636', 'Longview R/M' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54304', 'Bender Yard' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '54223', 'Westside #10 Readymix Co 29' UNION ALL
SELECT '16358', 'Metro Paving Indirect' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '16466', 'Penrose Sand and Gravel' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '16026', 'Northern A&P Indirect' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '44318', 'Salem Stone' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '54132', 'Etrm Fleet Maintenance' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16027', 'Southern A&P Indirect' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '11001', 'Alabama District' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '99056', 'Materials Finance' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '14001', 'Arkansas District' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '34103', 'Yellow Medicine Quarry' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '16020', 'Rocky Mtn Ready Mix District' UNION ALL
SELECT '44210', 'Garner Quarry' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '14001', 'Arkansas District' UNION ALL
SELECT '57104', 'Midlothian Quarry' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '54753', 'NTRM Aggregate Fleet' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '26125', 'Sully Mine' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '29722', 'Cheniere Portable R/M' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '44003', 'Greensboro District' UNION ALL
SELECT '54004', 'Houston District' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '54564', 'Tin Top S&G' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '54443', 'Whitney Ready Mix -P3' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '54003', 'Central TX Agg District' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '51301', 'Rock Hill Quarry' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '26326', 'Raccoon River Sand' UNION ALL
SELECT '11208', 'Theodore Marine Terminal' UNION ALL
SELECT '54626', 'Camey R/M' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '54063', 'Cement Division OH' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '21310', 'Six Mile Quarry' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '25106', 'Misc Indiana District' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '44409', 'Matthews Quarry' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '57101', 'Misc VA/MD District' UNION ALL
SELECT '54627', 'NTRM QC' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '25108', 'Noblesville Sand' UNION ALL
SELECT '54055', 'Northeast District OH' UNION ALL
SELECT '14050', 'Misc NERM/AR OH' UNION ALL
SELECT '16478', 'Capital - Ready Mix' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '11208', 'Theodore Marine Terminal' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '16396', 'Metro South RM Indirect' UNION ALL
SELECT '46007', 'Mag Spec Lime OH' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '54626', 'Camey R/M' UNION ALL
SELECT '54943', 'NERM - Plant Maintenance' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '21312', 'Red Oak Quarry' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '44001', 'Mid-Atlantic Div OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '99053', 'Human Resources' UNION ALL
SELECT '26101', 'Cedar Rapids Quarry' UNION ALL
SELECT '25802', 'Indiana Recycling #2' UNION ALL
SELECT '54753', 'NTRM Aggregate Fleet' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '54645', 'Mabank R/M' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '44002', 'Charlotte District' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '14204', 'Black Rock Quarry' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '54937', 'NTRM Plant Maintenance' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '54632', 'Denton R/M' UNION ALL
SELECT '31102', 'Boonsboro Quarry' UNION ALL
SELECT '54688', 'Greenville R/M' UNION ALL
SELECT '25108', 'Noblesville Sand' UNION ALL
SELECT '51204', 'Georgetown II Quarry' UNION ALL
SELECT '21207', 'Junction City Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '16322', 'Greeley 35th Asphalt Plant' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '20402', 'Jacksonville Marine Terminal' UNION ALL
SELECT '26818', 'Iowa Grading' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '99058', 'Materials - Treasury' UNION ALL
SELECT '54042', 'Misc NTRM OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '99004', 'Operations' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '16906', 'Taft Shop' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '54134', 'Ctrm Fleet Maintenance' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54554', 'Celina Aggregates' UNION ALL
SELECT '47501', 'Washita Quarry' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '16359', 'Northern Paving Indirect' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54915', 'San Antonio Equip Shop' UNION ALL
SELECT '54632', 'Denton R/M' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '44204', 'Belgrade Quarry' UNION ALL
SELECT '25111', 'Kentucky Ave Mine' UNION ALL
SELECT '44205', 'Rocky Point Quarry' UNION ALL
SELECT '44208', 'Clarks Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '26211', 'Moore Quarry' UNION ALL
SELECT '54695', 'Beaumont Dollinger R/M' UNION ALL
SELECT '25104', 'Cloverdale Quarry' UNION ALL
SELECT '14001', 'Arkansas District' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '47104', 'Sawyer Quarry' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '59907', 'Boats-Capt Elza' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '54741', 'ETRM Plant Maintenance' UNION ALL
SELECT '54058', 'SW RM Region District' UNION ALL
SELECT '44312', 'Statesville Quarry' UNION ALL
SELECT '47902', 'Rail Car Repair Shop' UNION ALL
SELECT '21003', 'North Georgia District' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '99066', 'Corp Accounting' UNION ALL
SELECT '99006', 'Purchasing' UNION ALL
SELECT '54466', 'Temple Ready Mix - P24' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '44805', 'Greensboro Grading Crew' UNION ALL
SELECT '27102', 'Blake Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '26803', 'Alden Portable Plant #2' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54937', 'NTRM Plant Maintenance' UNION ALL
SELECT '11118', 'Vance Quarry - Co 19' UNION ALL
SELECT '99004', 'Operations' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '21316', 'Lithonia Quarry' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '99008', 'Environmental Services' UNION ALL
SELECT '54764', 'NTRM Waste Management' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16399', 'Northern RMX Fleet' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54754', 'NTRM Concrete Recycling' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '26230', 'Fort Dodge Mine' UNION ALL
SELECT '16454', 'Rock-N-Rail' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54937', 'NTRM Plant Maintenance' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '44004', 'Raleigh District' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '54682', 'Portable RMX Plant 653' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '46007', 'Mag Spec Lime OH' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '44410', 'Mallard Creek Quarry' UNION ALL
SELECT '54056', 'South Metro District OH' UNION ALL
SELECT '25103', 'Carmel Sand' UNION ALL
SELECT '21304', 'Forsyth Quarry' UNION ALL
SELECT '44203', 'Franklin Quarry' UNION ALL
SELECT '99074', 'Shared Services' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '44211', 'Fountain Quarry' UNION ALL
SELECT '29740', 'LARM - Central Cement Delivery' UNION ALL
SELECT '54685', 'Mineola R/M' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '21313', 'Tyrone Quarry' UNION ALL
SELECT '25106', 'Misc Indiana District' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '46007', 'Mag Spec Lime OH' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '54404', 'Gregory Yard' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54941', 'CTRM - Plant Maintenance' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '54044', 'Misc CTRM OH' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54715', 'Freeport PTF Portable' UNION ALL
SELECT '54660', 'Spicewood R/M' UNION ALL
SELECT '29720', 'Bossier City R/M' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '54015', 'Natural Resources OH' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '54753', 'NTRM Aggregate Fleet' UNION ALL
SELECT '26124', 'Durham Mine' UNION ALL
SELECT '14515', 'NERM/AR Fleet Maintenance' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '20101', 'Perry Quarry' UNION ALL
SELECT '54626', 'Camey R/M' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '11203', 'Baldwin Yard' UNION ALL
SELECT '16468', 'Red Canyon Quarry' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '44207', 'Raleigh-Durham Quarry' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '46366', 'Shamrock S&G' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '29010', 'Misc LARM OH' UNION ALL
SELECT '99008', 'Environmental Services' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16363', 'Dispatch North' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '54565', 'Bells/Savoy S&G' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '54018', 'Mid-Central RM OH' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '21002', 'South Georgia District' UNION ALL
SELECT '26101', 'Cedar Rapids Quarry' UNION ALL
SELECT '57102', 'Doswell Quarry-VA' UNION ALL
SELECT '21002', 'South Georgia District' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '26101', 'Cedar Rapids Quarry' UNION ALL
SELECT '16466', 'Penrose Sand and Gravel' UNION ALL
SELECT '47101', 'Hugo Quarry' UNION ALL
SELECT '54797', 'SERM - Cement Delivery' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '25105', 'Belmont Sand' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '16909', 'Northern Area QC' UNION ALL
SELECT '47501', 'Washita Quarry' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '54554', 'Celina Aggregates' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '54741', 'ETRM Plant Maintenance' UNION ALL
SELECT '54041', 'Beaumont Orleans R/M TXI' UNION ALL
SELECT '54129', 'Ntrm Fleet Maintenance Central' UNION ALL
SELECT '44412', 'Bonds Quarry' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '44807', 'Greensboro Portable Plt' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '16005', 'Rocky Mountain Agg' UNION ALL
SELECT '59108', 'Burning Springs Mine' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '54013', 'SW Division OH' UNION ALL
SELECT '47110', 'Davis Quarry' UNION ALL
SELECT '55101', 'Milford Quarry - Utah' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '54132', 'Etrm Fleet Maintenance' UNION ALL
SELECT '25102', 'North Indianapolis Quarry' UNION ALL
SELECT '16473', 'Fleet Southern RMX' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '54796', 'SERM - Delivery' UNION ALL
SELECT '21002', 'South Georgia District' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '14050', 'Misc NERM/AR OH' UNION ALL
SELECT '54554', 'Celina Aggregates' UNION ALL
SELECT '44213', 'Castle Hayne Quarry' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '16394', 'Northern RM Indirect' UNION ALL
SELECT '16909', 'Northern Area QC' UNION ALL
SELECT '44252', 'Mid-Atlantic Op Serv' UNION ALL
SELECT '59116', 'Parkersburg Yard' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '55101', 'Milford Quarry - Utah' UNION ALL
SELECT '54791', 'NERM - Delivery' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '11117', 'ONeal Plant - Co 19' UNION ALL
SELECT '47108', 'Snyder Quarry' UNION ALL
SELECT '44306', 'Woodleaf Quarry' UNION ALL
SELECT '25106', 'Misc Indiana District' UNION ALL
SELECT '57002', 'VA/MD District' UNION ALL
SELECT '16481', 'Rand Retail Yard' UNION ALL
SELECT '31101', 'Pinesburg Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '54780', 'CTRM - Mid Central Delivery' UNION ALL
SELECT '16338', 'Del Camino Ready Mix' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '54742', 'CTM Main Location -  215' UNION ALL
SELECT '46304', 'Fairfield Quarry' UNION ALL
SELECT '26811', 'Des Moines Portable' UNION ALL
SELECT '87102', 'Bahama Rock' UNION ALL
SELECT '14204', 'Black Rock Quarry' UNION ALL
SELECT '39105', 'Spanish Springs Quarry-Co 2' UNION ALL
SELECT '14050', 'Misc NERM/AR OH' UNION ALL
SELECT '54741', 'ETRM Plant Maintenance' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '38106', 'Fort Calhoun Quarry' UNION ALL
SELECT '54456', 'MCRM Fleet Maint. North' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16305', 'Riverbend Sand & Gravel' UNION ALL
SELECT '80107', 'MMM Canada' UNION ALL
SELECT '16318', 'Gordon Pecos Asphalt Plant' UNION ALL
SELECT '54619', 'Euless R/M' UNION ALL
SELECT '29743', 'LARM - Central RM Delivery' UNION ALL
SELECT '46007', 'Mag Spec Lime OH' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '20101', 'Perry Quarry' UNION ALL
SELECT '36406', 'Randolph Mine' UNION ALL
SELECT '51210', 'Berkeley Quarry' UNION ALL
SELECT '44401', 'Kings Mountain Quarry' UNION ALL
SELECT '14140', 'NERM/AR Delivery Co 26' UNION ALL
SELECT '44405', 'Charlotte Quarry' UNION ALL
SELECT '44408', 'Arrowood Quarry' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '54555', 'Dallas Agg Terminal' UNION ALL
SELECT '54753', 'NTRM Aggregate Fleet' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54043', 'Misc ETRM OH' UNION ALL
SELECT '25001', 'Indiana District' UNION ALL
SELECT '21209', 'Ruby Quarry' UNION ALL
SELECT '47402', 'Mill Creek Limestone' UNION ALL
SELECT '46366', 'Shamrock S&G' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '44214', 'Lemon Springs Quarry' UNION ALL
SELECT '47117', 'Broken Bow S&G' UNION ALL
SELECT '44805', 'Greensboro Grading Crew' UNION ALL
SELECT '44805', 'Greensboro Grading Crew' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '21204', 'Augusta, GA Quarry' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '16026', 'Northern A&P Indirect' UNION ALL
SELECT '54077', 'North Texas Cement Area OH' UNION ALL
SELECT '36402', 'Greenwood Quarry - New' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54201', 'Beckmann Quarry' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '21004', 'Southeast Div OH' UNION ALL
SELECT '16308', 'Greeley 35th Sand & Gravel' UNION ALL
SELECT '21310', 'Six Mile Quarry' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '16025', 'Metro A&P Indirect' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54006', 'N Texas/Oklahoma Dist Office' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '54501', 'Chico Quarry' UNION ALL
SELECT '36405', 'Stamper Mine' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '47107', 'Mill Creek Quarry' UNION ALL
SELECT '25109', 'Noblesville Stone' UNION ALL
SELECT '99004', 'Operations' UNION ALL
SELECT '99057', 'Tax Department' UNION ALL
SELECT '16360', 'Southern Paving Indirect' UNION ALL
SELECT '51207', 'North Columbia' UNION ALL
SELECT '54570', 'Bridgeport Stone' UNION ALL
SELECT '14114', 'Jones Mill Quarry' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '33601', 'Manistee - Chemicals' UNION ALL
SELECT '54641', 'S Tyler R/M' UNION ALL
SELECT '11107', 'Auburn-Al Quarry' UNION ALL
SELECT '27202', 'Ottawa Quarry - New' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '14050', 'Misc NERM/AR OH' UNION ALL
SELECT '54731', 'Midlothian Cement' UNION ALL
SELECT '44807', 'Greensboro Portable Plt' UNION ALL
SELECT '44311', 'Reidsville Quarry' UNION ALL
SELECT '99070', 'Info Serv Operations' UNION ALL
SELECT '38802', 'Dubois Quarry' UNION ALL
SELECT '54307', 'Garwood Gravel' UNION ALL
SELECT '54239', 'Bird Hill Quarry' UNION ALL
SELECT '54755', 'ETRM Ready Mix Delivery' UNION ALL
SELECT '54058', 'SW RM Region District' UNION ALL
SELECT '54137', 'CTRM - Mid Central Fleet Maint' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54137', 'CTRM - Mid Central Fleet Maint' UNION ALL
SELECT '54658', 'Bryan Fountain R/M' UNION ALL
SELECT '54224', 'San Antonio Stone Lab' UNION ALL
SELECT '54415', 'Robstown Yard' UNION ALL
SELECT '54417', 'Robstown LRA Asphalt Plant' UNION ALL
SELECT '54057', 'Misc Central/SE District OH' UNION ALL
SELECT '54459', 'MCRM Ready Mix Delivery North' UNION ALL
SELECT '54203', 'Poteet Sand' UNION ALL
SELECT '54230', 'Medina Rock & Rail' UNION ALL
SELECT '54779', 'CTRM - Delivery' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '16398', 'Metro RMX Fleet' UNION ALL
SELECT '54474', 'MCRM Ready Mix Delivery South' UNION ALL
SELECT '61102', 'Granite Canyon Quarry' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '26304', 'Ames Mine' UNION ALL
SELECT '34102', 'St Cloud Quarry' UNION ALL
SELECT '38101', 'Weeping Water Mine' UNION ALL
SELECT '54733', 'Hunter Cement' UNION ALL
SELECT '21212', 'Savannah Marine Terminal' UNION ALL
SELECT '54901', 'San Antonio Elect Shop' UNION ALL
SELECT '21305', 'Jefferson Quarry' UNION ALL
SELECT '16021', 'Rocky Mountain Division OH' UNION ALL
SELECT '31001', 'Mag Spec Chemicals OH' UNION ALL
SELECT '16907', 'Southern Paving Shop' UNION ALL
SELECT '16466', 'Penrose Sand and Gravel' UNION ALL
SELECT '14508', 'NERM/AR Delivery' UNION ALL
SELECT '54719', 'NERM/AR Dispatch' UNION ALL
SELECT '46004', 'Ohio District' UNION ALL
SELECT '16306', 'Spec Agg Quarry' UNION ALL
SELECT '46602', 'Woodville - Lime' UNION ALL
SELECT '54204', 'Highway 211 Quarry' UNION ALL
SELECT '54244', 'SARM - Delivery Co 29' UNION ALL
SELECT '54751', 'NTRM Concrete Delivery' UNION ALL
SELECT '16358', 'Metro Paving Indirect'
) A
ORDER BY BU

--select * from #TBL_TEMP
SELECT	C.No_ AS Customer_No
		, C.Name AS Customer_Name
		, C.Client_Code
		, C.Address
		, C.City
		, C.County AS ST
		, C.[Post Code] AS Zip
		, C.Inactive
		, T.BU
		, T.BU_Name
FROM dbo.Examinetics$Contact C 
	LEFT OUTER JOIN #TBL_TEMP T ON T.BU = C.Client_Code COLLATE SQL_Latin1_General_CP1_CI_AS
WHERE C.[Company No_] = '100813'
	AND C.Type = 2
	AND C.Inactive = 0
ORDER BY C.Name

SELECT	T.BU
		, T.BU_Name
		, C.No_ AS Customer_No
		, C.Name AS Customer_Name
		, C.Client_Code
		, C.Address
		, C.City
		, C.County AS ST
		, C.[Post Code] AS Zip
		, C.Inactive

SELECT	C.No_ AS Customer_No
		, C.Name AS Customer_Name
		, C.Client_Code
		, C.Address
		, C.City
		, C.County AS ST
		, C.[Post Code] AS Zip
		, C.Inactive
		, T.BU
		, T.BU_Name
FROM dbo.Examinetics$Contact C 
	inner join #TBL_TEMP T ON T.BU = C.Client_Code COLLATE SQL_Latin1_General_CP1_CI_AS

where c.Client_Code in (
select T.BU collate SQL_Latin1_General_CP1_CI_AS
		--, T.BU_Name
		--, count(*) ct
FROM #TBL_TEMP T
	LEFT OUTER JOIN dbo.Examinetics$Contact C  ON T.BU = C.Client_Code COLLATE SQL_Latin1_General_CP1_CI_AS
--WHERE C.[Company No_] = '100813'
--	AND C.Type = 2
--	AND C.Inactive = 0
group by T.BU
		, T.BU_Name
having count(*) > 1)
order by C.Client_Code
--ORDER BY T.BU_Name
	