IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No	varchar(20)					COLLATE Latin1_General_100_CI_AS
	, [Lost - Do not include]	INT
	, [OK As is]			INT
	, [Last Tested 2019]	INT
	, [Move]				INT
	, [Move Date]			DATETIME
	, [New Business Rules]	INT
)

insert into #TBL_TEMP
values
 ('548988', 0, 1, NULL, NULL, NULL, NULL)
, ('565708', 0, 1, NULL, NULL, NULL, NULL)
, ('548547', 0, 1, NULL, NULL, NULL, NULL)
, ('549486', 0, 1, NULL, NULL, NULL, NULL)
, ('550835', 0, 1, NULL, NULL, NULL, NULL)
, ('542874', 0, 1, NULL, NULL, NULL, NULL)
, ('552754', 0, 1, NULL, NULL, NULL, NULL)
, ('519648', 0, 1, NULL, NULL, NULL, NULL)
, ('519648', 0, 1, NULL, NULL, NULL, NULL)
, ('530068', 0, 1, NULL, NULL, NULL, NULL)
, ('530068', 0, 1, NULL, NULL, NULL, NULL)
, ('522087', 0, 1, NULL, NULL, NULL, NULL)
, ('522087', 0, 1, NULL, NULL, NULL, NULL)
, ('533677', 0, 1, NULL, NULL, NULL, NULL)
, ('533677', 0, 1, NULL, NULL, NULL, NULL)
, ('518066', 0, 1, NULL, NULL, NULL, NULL)
, ('561139', 0, 1, NULL, NULL, NULL, NULL)
, ('561716', 0, 1, NULL, NULL, NULL, NULL)
, ('565586', 0, 1, NULL, NULL, NULL, NULL)
, ('544550', 0, 1, 0, 0, NULL, 0)
, ('558470', 1, 0, 0, 0, NULL, 0)
, ('542811', 0, 1, 0, 0, NULL, 0)
, ('539329', 1, 0, 0, 0, NULL, 0)
, ('555179', 0, 1, 0, 0, NULL, 0)
, ('556996', 1, 0, 0, 0, NULL, 0)
, ('545314', 1, 0, 0, 0, NULL, 0)
, ('549120', 1, 0, 0, 0, NULL, 0)
, ('554512', 0, 1, 0, 0, NULL, 0)
, ('554514', 0, 1, 0, 0, NULL, 0)
, ('547481', 0, 1, 0, 0, NULL, 0)
, ('558470', 0, 1, 0, 0, NULL, 0)
, ('545337', 1, 0, 0, 0, NULL, 0)
, ('549180', 1, 0, 0, 0, NULL, 0)
, ('546958', 1, 0, 0, 0, NULL, 0)
, ('546942', 1, 0, 0, 0, NULL, 0)
, ('549261', 1, 0, 0, 0, NULL, 0)
, ('500498', 1, 0, 0, 0, NULL, 0)
, ('514127', 1, 0, 0, 0, NULL, 0)
, ('547506', 0, 1, 0, 0, NULL, 0)
, ('558482', 0, 1, 0, 0, NULL, 0)
, ('551413', 0, 1, 0, 0, NULL, 0)
, ('551417', 0, 1, 0, 0, NULL, 0)
, ('554278', 0, 1, 0, 0, NULL, 0)
, ('555222', 0, 1, 0, 0, NULL, 0)
, ('549148', 0, 1, 0, 0, NULL, 0)
, ('557109', 0, 1, 0, 0, NULL, 0)
, ('546843', 0, 1, 0, 0, NULL, 0)
, ('545318', 1, 0, 0, 0, NULL, 0)
, ('549029', 1, 0, 0, 0, NULL, 0)
, ('563419', 1, 0, 0, 0, NULL, 0)
, ('557493', 0, 1, 0, 0, NULL, 0)
, ('549129', 1, 0, 0, 0, NULL, 0)
, ('545312', 1, 0, 0, 0, NULL, 0)
, ('545296', 0, 1, 0, 0, NULL, 0)
, ('546755', 1, 0, 0, 0, NULL, 0)
, ('543923', 0, 1, 0, 0, NULL, 0)
, ('547371', 1, 0, 0, 0, NULL, 0)
, ('557628', 0, 1, 0, 0, NULL, 0)
, ('556719', 0, 1, 0, 0, NULL, 0)
, ('548633', 0, 0, 1, 0, NULL, 0)
, ('557154', 0, 0, 0, 1, 44390, 0)
, ('539718', 0, 0, 1, 0, NULL, 0)
, ('550463', 0, 1, 0, 0, NULL, 0)
, ('545780', 0, 0, 0, 1, 44217, 0)
, ('544550', 0, 0, 0, 1, 44547, 0)
, ('547998', 1, 0, 0, 0, NULL, 0)
, ('545724', 0, 1, 0, 0, NULL, 0)
, ('511858', 1, 0, 0, 0, NULL, 0)
, ('554326', 0, 1, 0, 0, NULL, 0)
, ('543941', 0, 0, 0, 1, 44495, 0)
, ('548643', 0, 0, 0, 1, 44544, 0)
, ('544548', 0, 0, 0, 1, 44498, 0)
, ('513666', 1, 0, 0, 0, NULL, 0)
, ('545340', 0, 0, 0, 1, 44480, 0)
, ('512170', 0, 1, 0, 0, NULL, 0)
, ('520494', 0, 1, 0, 0, NULL, 0)
, ('548147', 0, 0, 0, 1, 44533, 0)
, ('515709', 0, 0, 0, 1, 44544, 0)
, ('548049', 0, 0, 0, 1, 44502, 0)
, ('548375', 0, 0, 0, 1, 44244, 0)
, ('548161', 0, 0, 0, 1, 44253, 0)
, ('545777', 0, 0, 0, 1, 44212, 0)
, ('542788', 0, 0, 0, 1, 44204, 0)
, ('522293', 0, 0, 0, 1, 44495, 0)
, ('517604', 0, 0, 0, 1, 44537, 0)
, ('552880', 0, 0, 0, 1, 44509, 0)
, ('539184', 1, 0, 0, 0, NULL, 0)
, ('552796', 1, 0, 0, 0, NULL, 0)
, ('549370', 0, 0, 0, 1, 44271, 0)
, ('546142', 0, 0, 0, 1, 44248, 0)
, ('543762', 0, 0, 0, 1, 44523, 0)
, ('539981', 1, 0, 0, 0, NULL, 0)
, ('522278', 1, 0, 0, 0, NULL, 0)
, ('521573', 0, 1, 0, 0, NULL, 0)
, ('547979', 0, 0, 0, 1, 44503, 0)
, ('556638', 0, 1, 0, 0, NULL, 0)
, ('507047', 1, 0, 0, 0, NULL, 0)
, ('555160', 1, 0, 0, 0, NULL, 0)
, ('519849', 0, 0, 0, 1, 44545, 0)
, ('555187', 0, 0, 0, 1, 44540, 0)
, ('509127', 1, 0, 0, 0, NULL, 0)
, ('516079', 0, 0, 0, 1, 44551, 0)
, ('543748', 1, 0, 0, 0, NULL, 0)
, ('555092', 1, 0, 0, 0, NULL, 0)
, ('545459', 1, 0, 0, 0, NULL, 0)
, ('547405', 0, 0, 0, 1, 44229, 0)
, ('547500', 0, 0, 0, 1, 44229, 0)
, ('549032', 0, 1, 0, 0, NULL, 0)
, ('557593', 0, 1, 0, 0, NULL, 0)
, ('555978', 0, 1, 0, 0, NULL, 0)
, ('551423', 0, 1, 0, 0, NULL, 0)
, ('557584', 1, 0, 0, 0, NULL, 0)
, ('565040', 1, 0, 0, 0, NULL, 0)
, ('559874', 0, 1, 0, 0, NULL, 0)
, ('549246', 0, 1, 0, 0, NULL, 0)
, ('549255', 0, 1, 0, 0, NULL, 0)
, ('546933', 0, 1, 0, 0, NULL, 0)
, ('562916', 0, 1, 0, 0, NULL, 0)
, ('548562', 0, 1, 0, 0, NULL, 0)
, ('548166', 0, 1, 0, 0, NULL, 0)
, ('557502', 0, 1, 0, 0, NULL, 0)
, ('564026', 0, 1, 0, 0, NULL, 0)
, ('502626', 1, 0, 0, 0, NULL, 0)
, ('561101', 0, 1, 0, 0, NULL, 0)
, ('535923', 0, 1, 0, 0, NULL, 0)
, ('539976', 0, 1, 0, 0, NULL, 0)
, ('548513', 0, 1, 0, 0, NULL, 0)
, ('557923', 0, 1, 0, 0, NULL, 0)
, ('545090', 0, 1, 0, 0, NULL, 0)
, ('549844', 0, 1, 0, 0, NULL, 0)
, ('547352', 0, 1, 0, 0, NULL, 0)
, ('549943', 0, 1, 0, 0, NULL, 0)
, ('551693', 0, 1, 0, 0, NULL, 0)
, ('546215', 0, 1, 0, 0, NULL, 0)
, ('547349', 0, 1, 0, 0, NULL, 0)
, ('549947', 0, 1, 0, 0, NULL, 0)
, ('539735', 0, 1, 0, 0, NULL, 0)
, ('529672', 1, 0, 0, 0, NULL, 0)
, ('557486', 0, 1, 0, 0, NULL, 0)
, ('546219', 0, 1, 0, 0, NULL, 0)
, ('547983', 0, 1, 0, 0, NULL, 0)
, ('549385', 0, 1, 0, 0, NULL, 0)
, ('536791', 0, 1, 0, 0, NULL, 0)
, ('512217', 0, 1, 0, 0, NULL, 0)
, ('549177', 0, 1, 0, 0, NULL, 0)
, ('544385', 0, 1, 0, 0, NULL, 0)
, ('539525', 0, 1, 0, 0, NULL, 0)
, ('543284', 0, 1, 0, 0, NULL, 0)
, ('548075', 0, 1, 0, 0, NULL, 0)
, ('524370', 0, 1, 0, 0, NULL, 0)
, ('550166', 0, 1, 0, 0, NULL, 0)
, ('528650', 0, 1, 0, 0, NULL, 0)
, ('539832', 0, 1, 0, 0, NULL, 0)
, ('545316', 0, 1, 0, 0, NULL, 0)
, ('560393', 0, 1, 0, 0, NULL, 0)
, ('515732', 0, 1, 0, 0, NULL, 0)
, ('524314', 0, 1, 0, 0, NULL, 0)
, ('536350', 0, 1, 0, 0, NULL, 0)
, ('509223', 0, 1, 0, 0, NULL, 0)
, ('536349', 0, 1, 0, 0, NULL, 0)
, ('515730', 0, 1, 0, 0, NULL, 0)
, ('560017', 0, 1, 0, 0, NULL, 0)
, ('536826', 0, 1, 0, 0, NULL, 0)
, ('498111', 0, 1, 0, 0, NULL, 0)
, ('534412', 0, 1, 0, 0, NULL, 0)
, ('534413', 0, 1, 0, 0, NULL, 0)
, ('549748', 0, 1, 0, 0, NULL, 0)
, ('548934', 0, 1, 0, 0, NULL, 0)
, ('562791', 1, 0, 0, 0, NULL, 0)
, ('546153', 1, 0, 0, 0, NULL, 0)
, ('557124', 0, 1, 0, 0, NULL, 0)
, ('556181', 0, 1, 0, 0, NULL, 0)
, ('561475', 0, 1, 0, 0, NULL, 0)
, ('556637', 0, 1, 0, 0, NULL, 0)
, ('557107', 0, 1, 0, 0, NULL, 0)
, ('556355', 0, 1, 0, 0, NULL, 0)
, ('548511', 0, 1, 0, 0, NULL, 0)
, ('539705', 0, 0, 0, 1, 44213, 0)
, ('542780', 1, 0, 0, 0, NULL, 0)
, ('537390', 0, 1, 0, 0, NULL, 0)
, ('560405', 0, 1, 0, 0, NULL, 0)
, ('560406', 0, 1, 0, 0, NULL, 0)
, ('560407', 0, 1, 0, 0, NULL, 0)
, ('560408', 0, 1, 0, 0, NULL, 0)
, ('560409', 0, 1, 0, 0, NULL, 0)
, ('560410', 0, 1, 0, 0, NULL, 0)
, ('563296', 0, 1, 0, 0, NULL, 0)
, ('564193', 0, 1, 0, 0, NULL, 0)
, ('560401', 0, 1, 0, 0, NULL, 0)
, ('510728', 0, 1, 0, 0, NULL, 0)
, ('545958', 0, 1, 0, 0, NULL, 0)
, ('547472', 0, 1, 0, 0, NULL, 0)
, ('545974', 0, 0, 0, 1, 44471, 0)
, ('565029', 0, 1, 0, 0, NULL, 0)
, ('565028', 0, 1, 0, 0, NULL, 0)
, ('533796', 1, 0, 0, 0, NULL, 0)
, ('534205', 0, 1, 0, 0, NULL, 0)
, ('539762', 0, 1, 0, 0, NULL, 0)
, ('553776', 1, 0, 0, 0, NULL, 0)
, ('541324', 0, 1, 0, 0, NULL, 0)
, ('542830', 0, 1, 0, 0, NULL, 0)
, ('563577', 0, 1, 0, 0, NULL, 0)
, ('547416', 1, 0, 0, 0, NULL, 0)
, ('548157', 1, 0, 0, 0, NULL, 0)
, ('538805', 0, 1, 0, 0, NULL, 0)
, ('510764', 0, 1, 0, 0, NULL, 0)
, ('548040', 1, 0, 0, 0, NULL, 0)
, ('545814', 1, 0, 0, 0, NULL, 0)
, ('548575', 0, 1, 0, 0, NULL, 0)
, ('507219', 1, 0, 0, 0, NULL, 0)
, ('487573', 1, 0, 0, 0, NULL, 0)
, ('545130', 0, 1, 0, 0, NULL, 0)
, ('549155', 0, 1, 0, 0, NULL, 0)
, ('557928', 0, 1, 0, 0, NULL, 0)
, ('559122', 0, 1, 0, 0, NULL, 0)
, ('552753', 0, 1, 0, 0, NULL, 0)
, ('506343', 1, 0, 0, 0, NULL, 0)
, ('543497', 1, 0, 0, 0, NULL, 0)
, ('514915', 0, 1, 0, 0, NULL, 0)
, ('557495', 0, 1, 0, 0, NULL, 0)
, ('549136', 0, 1, 0, 0, NULL, 0)
, ('549136', 0, 1, 0, 0, NULL, 0)
, ('534214', 0, 1, 0, 0, NULL, 0)
, ('540997', 0, 1, 0, 0, NULL, 0)
, ('544075', 0, 0, 0, 1, 44228, 0)
, ('546590', 0, 0, 0, 1, 44228, 0)
, ('548360', 0, 0, 0, 1, 44228, 0)
, ('548366', 0, 0, 0, 1, 44228, 0)
, ('548365', 0, 0, 0, 1, 44228, 0)
, ('548376', 0, 0, 0, 1, 44228, 0)
, ('545896', 0, 0, 0, 1, 44228, 0)
, ('543483', 0, 1, 0, 0, NULL, 0)
, ('548055', 0, 1, 0, 0, NULL, 0)
, ('543498', 1, 0, 0, 0, NULL, 0)
, ('541090', 0, 1, 0, 0, NULL, 0)
, ('556660', 0, 1, 0, 0, NULL, 0)
, ('558498', 0, 1, 0, 0, NULL, 0)
, ('540742', 0, 1, 0, 0, NULL, 0)
, ('545331', 0, 1, 0, 0, NULL, 0)
, ('546175', 0, 1, 0, 0, NULL, 0)
, ('550826', 1, 0, 0, 0, NULL, 0)
, ('542885', 1, 0, 0, 0, NULL, 0)
, ('556580', 0, 1, 0, 0, NULL, 0)
, ('511838', 1, 0, 0, 0, NULL, 0)
, ('551426', 0, 1, 0, 0, NULL, 0)
, ('551756', 0, 1, 0, 0, NULL, 0)
, ('551817', 0, 1, 0, 0, NULL, 0)
, ('551705', 0, 1, 0, 0, NULL, 0)
, ('553389', 0, 1, 0, 0, NULL, 0)
, ('552079', 0, 1, 0, 0, NULL, 0)
, ('555218', 0, 1, 0, 0, NULL, 0)
, ('519648', 0, 0, 0, 1, 44544, 0)
, ('519648', 0, 0, 0, 0, NULL, 0)
, ('522087', 0, 0, 0, 1, 44544, 0)
, ('522087', 0, 0, 0, 0, NULL, 0)
, ('530068', 0, 0, 0, 1, 44546, 0)
, ('530068', 0, 0, 0, 0, NULL, 0)
, ('533677', 0, 0, 0, 1, 44546, 0)
, ('533677', 0, 0, 0, 0, NULL, 0)
, ('555854', 0, 1, 0, 0, NULL, 0)
, ('548144', 0, 1, 0, 0, NULL, 0)
, ('555847', 0, 1, 0, 0, NULL, 0)
, ('550701', 1, 0, 0, 0, NULL, 0)
, ('555157', 1, 0, 0, 0, NULL, 0)
, ('545124', 0, 1, 0, 0, NULL, 0)
, ('564887', 0, 1, 0, 0, NULL, 0)
, ('546761', 0, 1, 0, 0, NULL, 0)
, ('556049', 0, 1, 0, 0, NULL, 0)
, ('511055', 1, 0, 0, 0, NULL, 0)
, ('549258', 0, 0, 0, 1, 44248, 0)
, ('547486', 0, 0, 0, 1, 44237, 0)
, ('549192', 0, 1, 0, 0, NULL, 0)
, ('560449', 0, 1, 0, 0, NULL, 0)
, ('546500', 1, 0, 0, 0, NULL, 0)
, ('542919', 0, 1, 0, 0, NULL, 0)
, ('547505', 1, 0, 0, 0, NULL, 0)
, ('556893', 1, 0, 0, 0, NULL, 0)
, ('504050', 0, 1, 0, 0, NULL, 0)
, ('556968', 0, 1, 0, 0, NULL, 0)
, ('556593', 0, 1, 0, 0, NULL, 0)
, ('556886', 0, 1, 0, 0, NULL, 0)
, ('557563', 0, 1, 0, 0, NULL, 0)
, ('556898', 0, 1, 0, 0, NULL, 0)
, ('558623', 0, 1, 0, 0, NULL, 0)
, ('557512', 0, 1, 0, 0, NULL, 0)
, ('555087', 0, 1, 0, 0, NULL, 0)
, ('559362', 0, 1, 0, 0, NULL, 0)
, ('551313', 0, 1, 0, 0, NULL, 0)
, ('556969', 0, 1, 0, 0, NULL, 0)
, ('558828', 0, 1, 0, 0, NULL, 0)
, ('550857', 0, 1, 0, 0, NULL, 0)
, ('546211', 0, 1, 0, 0, NULL, 0)
, ('547363', 0, 1, 0, 0, NULL, 0)
, ('545718', 0, 1, 0, 0, NULL, 0)
, ('555299', 0, 1, 0, 0, NULL, 0)
, ('557527', 0, 1, 0, 0, NULL, 0)
, ('557508', 0, 1, 0, 0, NULL, 0)
, ('558330', 0, 1, 0, 0, NULL, 0)
, ('556219', 0, 1, 0, 0, NULL, 0)
, ('556822', 0, 1, 0, 0, NULL, 0)
, ('555347', 0, 1, 0, 0, NULL, 0)
, ('556255', 0, 1, 0, 0, NULL, 0)
, ('558270', 0, 1, 0, 0, NULL, 0)
, ('556221', 0, 1, 0, 0, NULL, 0)
, ('558638', 0, 1, 0, 0, NULL, 0)
, ('556665', 0, 1, 0, 0, NULL, 0)
, ('558852', 0, 1, 0, 0, NULL, 0)
, ('557001', 0, 1, 0, 0, NULL, 0)
, ('559340', 0, 1, 0, 0, NULL, 0)
, ('555830', 0, 1, 0, 0, NULL, 0)
, ('556648', 0, 1, 0, 0, NULL, 0)
, ('556999', 0, 1, 0, 0, NULL, 0)
, ('548852', 0, 1, 0, 0, NULL, 0)
, ('551042', 0, 1, 0, 0, NULL, 0)
, ('551234', 0, 1, 0, 0, NULL, 0)
, ('556250', 0, 1, 0, 0, NULL, 0)
, ('556218', 0, 1, 0, 0, NULL, 0)
, ('558265', 0, 1, 0, 0, NULL, 0)
, ('558650', 0, 1, 0, 0, NULL, 0)
, ('559835', 0, 1, 0, 0, NULL, 0)
, ('555243', 0, 1, 0, 0, NULL, 0)
, ('555493', 0, 1, 0, 0, NULL, 0)
, ('557101', 0, 1, 0, 0, NULL, 0)
, ('557802', 0, 1, 0, 0, NULL, 0)
, ('491856', 0, 1, 0, 0, NULL, 0)
, ('517529', 0, 1, 0, 0, NULL, 0)
, ('560174', 0, 1, 0, 0, NULL, 0)
, ('556185', 0, 1, 0, 0, NULL, 0)
, ('557916', 0, 1, 0, 0, NULL, 0)
, ('558009', 0, 1, 0, 0, NULL, 0)
, ('563183', 0, 1, 0, 0, NULL, 0)
, ('559830', 0, 1, 0, 0, NULL, 0)
, ('555200', 0, 1, 0, 0, NULL, 0)
, ('557538', 0, 1, 0, 0, NULL, 0)
, ('560572', 0, 1, 0, 0, NULL, 0)
, ('559879', 0, 1, 0, 0, NULL, 0)
, ('556725', 0, 1, 0, 0, NULL, 0)
, ('555191', 0, 1, 0, 0, NULL, 0)
, ('555502', 0, 1, 0, 0, NULL, 0)
, ('557505', 0, 1, 0, 0, NULL, 0)
, ('559235', 0, 1, 0, 0, NULL, 0)
, ('560124', 0, 1, 0, 0, NULL, 0)
, ('556197', 0, 1, 0, 0, NULL, 0)
, ('557805', 0, 1, 0, 0, NULL, 0)
, ('565227', 0, 1, 0, 0, NULL, 0)
, ('559130', 0, 1, 0, 0, NULL, 0)
, ('559335', 0, 1, 0, 0, NULL, 0)
, ('556604', 0, 1, 0, 0, NULL, 0)
, ('548509', 0, 1, 0, 0, NULL, 0)
, ('544487', 0, 1, 0, 0, NULL, 0)
, ('560031', 0, 1, 0, 0, NULL, 0)
, ('557822', 0, 1, 0, 0, NULL, 0)
, ('508782', 0, 1, 0, 0, NULL, 0)
, ('555090', 0, 0, 0, 1, 44348, 0)
, ('561476', 0, 0, 0, 1, 44436, 0)
, ('555088', 0, 0, 0, 1, 44348, 0)
, ('556753', 0, 0, 0, 1, 44383, 0)
, ('556755', 0, 0, 0, 1, 44385, 0)
, ('551059', 0, 0, 0, 1, 44271, 0)
, ('556756', 0, 0, 0, 1, 44370, 0)
, ('556738', 0, 0, 0, 1, 44383, 0)
, ('556729', 0, 0, 0, 1, 44384, 0)
, ('557114', 0, 0, 0, 1, 44400, 0)
, ('557114', 1, 0, 0, 0, NULL, 0)
, ('556728', 0, 0, 0, 1, 44383, 0)
, ('558673', 0, 0, 0, 1, 44414, 0)
, ('556727', 0, 0, 0, 1, 44378, 0)
, ('557127', 0, 0, 0, 1, 44400, 0)
, ('561493', 0, 0, 0, 1, 44447, 0)
, ('561497', 0, 0, 0, 1, 44447, 0)
, ('561466', 0, 0, 0, 1, 44449, 0)
, ('561473', 0, 0, 0, 1, 44447, 0)
, ('561472', 0, 0, 0, 1, 44450, 0)
, ('563717', 0, 0, 0, 0, NULL, 1)
, ('507267', 0, 0, 1, 0, NULL, 0)
, ('536094', 0, 0, 1, 0, NULL, 0)
, ('529682', 0, 1, 0, 0, NULL, 0)
, ('529683', 0, 0, 1, 0, NULL, 0)
, ('534226', 0, 0, 1, 0, NULL, 0)
, ('538822', 0, 0, 1, 0, NULL, 0)
, ('558273', 0, 1, 0, 0, NULL, 0)
, ('548908', 0, 1, 0, 0, NULL, 0)
, ('545406', 0, 1, 0, 0, NULL, 0)
, ('545405', 0, 1, 0, 0, NULL, 0)
, ('546216', 0, 1, 0, 0, NULL, 0)
, ('545721', 0, 1, 0, 0, NULL, 0)
, ('548932', 0, 1, 0, 0, NULL, 0)
, ('534817', 0, 0, 1, 0, NULL, 0)
, ('535928', NULL, NULL, NULL, NULL, NULL, NULL)
, ('546527', 0, 1, 0, 0, NULL, 0)
, ('539264', 0, 0, 0, 0, NULL, 1)
, ('549353', 0, 0, 0, 0, NULL, 1)
, ('551415', 0, 1, 0, 0, NULL, 0)
, ('538371', 0, 0, 0, 0, NULL, 1)
, ('535938', 0, 0, 0, 0, NULL, 1)
, ('554751', 0, 1, 0, 0, NULL, 0)
, ('551650', 0, 0, 0, 0, NULL, 1)
, ('535995', 0, 0, 1, 0, NULL, 0)
, ('542281', 0, 0, 1, 0, NULL, 0)
, ('540524', 0, 0, 1, 0, NULL, 0)
, ('558158', 0, 1, 0, 0, NULL, 0)
, ('558559', 0, 0, 0, 0, NULL, 1)
, ('554646', 0, 0, 0, 0, NULL, 1)
, ('549729', 0, 0, 1, 0, NULL, 0)
, ('564969', 0, 0, 1, 0, NULL, 0)
, ('538701', 0, 0, 0, 0, NULL, 1)
, ('558437', 0, 1, 0, 0, NULL, 0)
, ('377957', 0, 0, 0, 0, NULL, 1)
, ('377954', 0, 0, 0, 0, NULL, 1)
, ('545632', 0, 1, 0, 0, NULL, 0)
, ('561599', 0, 0, 0, 0, NULL, 1)
, ('558010', 0, 1, 0, 0, NULL, 0)
, ('556675', 0, 1, 0, 0, NULL, 0)
, ('549291', 0, 0, 0, 0, NULL, 1)
, ('549299', 0, 0, 1, 0, NULL, 0)
, ('544007', 0, 1, 0, 0, NULL, 0)
, ('545359', 0, 1, 0, 0, NULL, 0)
, ('566143', 0, 1, NULL, NULL, NULL, NULL)
, ('520100', 0, 1, NULL, NULL, NULL, NULL)
, ('548148', 0, 1, NULL, NULL, NULL, NULL)


SELECT x.[WO_Type]
		,x.[Company_No]
		,x.[Company_Name]
		,x.[Customer_No]
		,x.[Customer_Name]
		,x.[Service_Address]
		,x.[Service_City]
		,x.[Service_State]
		,x.[Service_Postal_Code]
		,x.[New_Customer]
		,x.[WO_No]
		,x.[WO_Status]
		,CASE
			WHEN x.Customer_Type is null THEN x.Service_Start_Date
			WHEN x.Customer_Type = 'BACKLOG' THEN '2021-03-01'
			WHEN x.Customer_Type = 'SCHEDULED' THEN x.Service_Start_Date
			WHEN x.Customer_Type = 'CORPORATE' THEN x.Service_Start_Date
			WHEN x.Customer_Type = 'NEW_CUSTOMER' THEN '2021-07-01'
			WHEN x.Customer_Type = 'Jan-Mar' THEN '2021-03-01'
			WHEN x.Customer_Type = 'Mar-May' THEN x.Service_Start_Date
			WHEN x.Customer_Type = 'Jun-Jul' THEN x.Service_Start_Date
			WHEN x.Customer_Type = 'Aug-Dec' and x.Service_Start_Date < '2021' THEN DATEADD(year, 1, x.Service_Start_Date)
			WHEN x.Customer_Type = 'Aug-Dec' THEN x.Service_Start_Date
		END as Service_Start_Date
		,CASE
			WHEN x.Customer_Type is null THEN x.Service_End_Date
			WHEN x.Customer_Type = 'BACKLOG' THEN DATEADD(day,ROUND(x.WOL_OHS_Days, 0),'2021-03-01')
	  		WHEN x.Customer_Type = 'SCHEDULED' THEN x.Service_End_Date
			WHEN x.Customer_Type = 'CORPORATE' THEN x.Service_End_Date
			WHEN x.Customer_Type = 'NEW_CUSTOMER' THEN DATEADD(day, ROUND(x.WOL_OHS_Days, 0), '2021-07-01')
			WHEN x.Customer_Type = 'Jan-Mar' THEN DATEADD(day,ROUND(x.WOL_OHS_Days, 0),'2021-03-01')
			WHEN x.Customer_Type = 'Mar-May' THEN x.Service_End_Date
			WHEN x.Customer_Type = 'Jun-Jul' THEN x.Service_End_Date
			WHEN x.Customer_Type = 'Aug-Dec' and x.Service_End_Date < '2021' THEN DATEADD(year, 1, x.Service_End_Date)
			WHEN x.Customer_Type = 'Aug-Dec' THEN x.Service_End_Date
		END as Service_End_Date
		--,[Service_Start_Date]
		--,[Service_End_Date]
		,x.[PREV_WO_No]
		,x.[PREV_Service_Start_Date]
		,x.[PREV_Service_End_Date]
		,x.[PREV_Service_Type]
		,x.[PREV_WO_Status]
		,x.[WOL_OHS_Days]
		,x.Customer_Type
		,CASE
			WHEN x.Customer_Type = 'CORPORATE' THEN '0'
			WHEN x.CUSTOMER_TYPE= 'SCHEDULED' THEN '0'
			WHEN x.Customer_Type = 'BACKLOG'THEN '3'
			WHEN x.Customer_Type = 'NEW_CUSTOMER' THEN '6'
			WHEN x.Customer_Type = 'Jan-Mar' THEN '3'
			WHEN x.Customer_Type = 'Mar-May' THEN '1'
			WHEN x.Customer_Type = 'Jun-Jul' THEN '1'
			WHEN x.Customer_Type = 'Aug-Dec' THEN '.75'
		END as Forward_Periods
		,CASE
			WHEN x.Customer_Type = 'CORPORATE' THEN '0'
			WHEN x.CUSTOMER_TYPE= 'SCHEDULED' THEN '0'
			WHEN x.Customer_Type = 'BACKLOG'THEN '4'
			WHEN x.Customer_Type = 'NEW_CUSTOMER' THEN '6'
			WHEN x.Customer_Type = 'Jan-Mar' THEN '3'
			WHEN x.Customer_Type = 'Mar-May' THEN '1'
			WHEN x.Customer_Type = 'Jun-Jul' THEN '1'
			WHEN x.Customer_Type = 'Aug-Dec' THEN '.75'
		END as Backwards_Periods
		--,x.Move
		--,x.[Move Date]
		--,x.[Lost - Do not include]
		--,x.[OK As is ]
		--,x.[Last Tested 2019]
		--,x.[New Business Rules]
		--,CASE
		--	WHEN (DATEDIFF(month, Service_Start_Date, PREV_Service_Start_Date) % 12) > 1 THEN 'Rolled over?'
		--END
		--,(DATEDIFF(month, DATEADD(year, 1, PREV_Service_Start_Date), Service_Start_Date)) % 12 as Varience_Between_Start_Dates
FROM (
SELECT  jobs.[WO_Type]
      ,jobs.[Company_No]
      ,jobs.[Company_Name]
      ,jobs.[Customer_No]
      ,jobs.[Customer_Name]
      ,jobs.[Service_Address]
      ,jobs.[Service_City]
      ,jobs.[Service_State]
      ,jobs.[Service_Postal_Code]
      ,jobs.[New_Customer]
      ,jobs.[WO_No]
      ,jobs.[WO_Status]
      --,jobs.[Service_Start_Date]
	  ,CASE
		WHEN jl.Move = 0 or jl.Move is null THEN jobs.Service_Start_Date
		WHEN jl.Move = 1 THEN jl.[Move Date]
	  END as [Service_Start_Date]
      --,jobs.[Service_End_Date]
	  ,CASE
		WHEN jl.Move = 0 or jl.Move is null THEN jobs.Service_End_Date
		WHEN jl.Move = 1 THEN DATEADD(day,ROUND(jobs.WOL_OHS_Days, 0), jl.[Move Date])
	  END as [Service_End_Date]
      ,jobs.[PREV_WO_No]
      ,jobs.[PREV_Service_Start_Date]
      ,jobs.[PREV_Service_End_Date]
      ,jobs.[PREV_Service_Type]
      ,jobs.[PREV_WO_Status]
      ,jobs.[WOL_OHS_Days]
      ,CASE
			WHEN jobs.Company_Name in ('BNSF CORP', 'CSX TRANSPORTATION INC', 'SOUTHWEST AIRLINES', 'UNITED AIRLINES', 'ENBRIDGE INC', 'MCLAREN HEALTH CARE', 'TRANSCANADA PIPELINE', 'ALLIANT ENERGY CORP', 'MARTIN MARIETTA MATERIALS INC') THEN 'CORPORATE'
			WHEN jobs.New_Customer = 'NEW' and jobs.PREV_Service_Start_Date is null and jobs.WO_Status in ('OPEN', 'REQUESTED', 'VERBAL') THEN 'NEW_CUSTOMER'
			WHEN jobs.New_Customer = 'EXISTING' and jl. [New Business Rules] = 1 THEN 'NEW_CUSTOMER'
			WHEN jobs.WO_Status in ('BOOKED', 'SERVICED') and YEAR(jobs.Service_Start_Date) = 2021 THEN 'SCHEDULED'
			WHEN jobs.New_Customer = 'EXISTING' and jobs.Service_Start_Date < '2020-01-01' and jobs.WO_Status in ('OPEN', 'REQUESTED', 'VERBAL') THEN 'BACKLOG' --Great deal of freedom
			WHEN jobs.Service_Start_Date >= '2021-01-01' and jobs.PREV_Service_Start_Date < '2020-01-01' THEN 'BACKLOG' --Great deal of freedom
			WHEN jobs.New_Customer = 'EXISTING' and jobs.Service_Start_Date >= '2020-01-01' and jobs.Service_Start_Date <= '2020-03-15' and jobs.WO_Status in ('OPEN', 'REQUESTED', 'VERBAL') THEN 'Jan-Mar'
			WHEN jobs.Service_Start_Date >= '2021-01-01' and jobs.Service_Start_Date <= '2021-03-15' and jobs.PREV_Service_Start_Date >= '2020-01-01' and jobs.PREV_Service_Start_Date <= '2020-03-15' THEN 'Jan-Mar'
			WHEN jobs.Service_Start_Date >= '2021-01-01' and jobs.Service_Start_Date <= '2021-03-15' and jl.[OK As is ] = 1 THEN 'Jan-Mar'
			WHEN jl.Move = 1 and jl.[Move Date] >= '2021-01-01' and jl.[Move Date] <= '2021-03-15' THEN 'Jan-Mar'
			WHEN jobs.New_Customer = 'EXISTING' and jobs.Service_Start_Date >= '2020-03-16' and jobs.Service_Start_Date <= '2020-05-31' and jobs.WO_Status in ('OPEN', 'REQUESTED', 'VERBAL') THEN 'Mar-May'
			WHEN jobs.Service_Start_Date >= '2021-03-16' and jobs.Service_Start_Date <= '2021-05-31' and jobs.PREV_Service_Start_Date >= '2020-03-16' and jobs.PREV_Service_Start_Date <= '2020-05-31' and jobs.WO_Status in ('OPEN', 'REQUESTED', 'VERBAL') THEN 'Mar-May'
			WHEN jobs.Service_Start_Date >= '2021-03-16' and jobs.Service_Start_Date <= '2021-05-31' and jl.[OK As is ] = 1 THEN 'Mar-May'
			WHEN jl.Move = 1 and jl.[Move Date] >= '2021-03-16' and jl.[Move Date] <= '2021-05-31' THEN 'Mar-May'
			WHEN jobs.New_Customer = 'EXISTING' and jobs.Service_Start_Date >= '2020-06-01' and jobs.Service_Start_Date < '2020-08-01' and jobs.WO_Status in ('OPEN', 'REQUESTED', 'VERBAL') THEN 'Jun-Jul'
			WHEN jobs.New_Customer = 'EXISTING' and jobs.Service_Start_Date >= '2021-06-01' and jobs.Service_Start_Date < '2021-08-01' and jobs.PREV_Service_Start_Date >= '2020-06-01' and jobs.PREV_Service_Start_Date < '2020-08-01' and jobs.WO_Status in ('OPEN', 'REQUESTED', 'VERBAL') THEN 'Jun-Jul'
			WHEN jobs.Service_Start_Date >= '2021-06-01' and jobs.Service_Start_Date < '2021-08-01' and jl.[OK As is ] = 1 THEN 'Jun-Jul'
			WHEN jl.Move = 1 and jl.[Move Date] >= '2021-06-01' and jl.[Move Date] < '2021-08-01' THEN 'Jun-Jul'
			WHEN jobs.New_Customer = 'EXISTING' and jobs.Service_Start_Date >= '2020-08-01' and jobs.Service_Start_Date < '2020-12-31'and jobs.WO_Status in ('OPEN', 'REQUESTED', 'VERBAL') THEN 'BACKLOG' --Great deal of freedom
			WHEN jobs.Service_Start_Date >= '2021-08-01' and jobs.Service_Start_Date < '2021-12-31' and jobs.PREV_Service_Start_Date >= '2020-08-01' and jobs.PREV_Service_Start_Date < '2020-12-31' and jobs.WO_Status in ('OPEN', 'REQUESTED', 'VERBAL') THEN 'Aug-Dec'
			WHEN jobs.Service_Start_Date >= '2021-08-01' and jobs.Service_Start_Date < '2021-12-31' and jl.[OK As is ] = 1 THEN 'Aug-Dec'
			WHEN jl.Move = 1 and jl.[Move Date] >= '2021-08-01' and jl.[Move Date] < '2021-12-31' THEN 'Aug-Dec'
			WHEN jobs.Service_Start_Date >= '2020-08-01' and jobs.Service_Start_Date < '2020-12-31' and jobs.WO_Status not in ('OPEN', 'REQUESTED', 'VERBAL', 'LOST', 'CANCELLED', 'CLOSED') THEN 'Aug-Dec'
			WHEN jobs.Service_Start_Date >= '2021-08-01' and jobs.Service_Start_Date < '2021-12-31' and jobs.PREV_Service_Start_Date <= '2020-01-01' and jobs.WO_Status in ('OPEN', 'REQUESTED', 'VERBAL') THEN 'BACKLOG' --Great deal of freedom
			WHEN jobs.WO_Type = 'BACKLOG' THEN 'BACKLOG'
			WHEN jl.[Last Tested 2019] = 1 THEN 'BACKLOG'
		END AS [Customer_Type]
		,jl.[Lost - Do not include]
		,JL.[OK As is]
		,[Last Tested 2019]
		,jl.Move
		,jl.[Move Date]
		,jl.[New Business Rules]
from
(
SELECT	'BACKLOG'					AS WO_Type
		, C.[Company No_]			AS Company_No
		, C.[Company Name]			AS Company_Name
		, WOH.[Customer No_]		AS Customer_No
		, WOH.[Customer Name]		AS Customer_Name
		, WOH.[Service Address]		AS Service_Address
		, WOH.[Service City]		AS Service_City
		, WOH.[Service State]		AS Service_State
		, WOH.[Service Post Code]	AS Service_Postal_Code
		, RM.name					AS Region_Name
		, WOH.[New Customer]		AS New_Customer
		, WOH.No_					AS WO_No
		, S.WO_Status				AS WO_Status
		, S.Service_Start_Date		AS Service_Start_Date
		, S.Service_End_Date		AS Service_End_Date
		, COALESCE(WOL.WOL_OHS_Days, 0) AS WOL_OHS_Days
		, NULL						AS PREV_WO_No
		, NULL						AS PREV_Service_Start_Date
		, NULL						AS PREV_Service_End_Date
		, NULL						AS PREV_Service_Type
		, NULL						AS PREV_WO_Status
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	LEFT OUTER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
		-- WOL_OHS_Days & WOL_Unit_Days
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
			FROM
			(
				SELECT	WO_No
						, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
								THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
				FROM
				(
					SELECT	WOH.No_ AS WO_No
							, S.WO_Status
							, WOL.Type AS WOL_Type
							, WOL.No_ AS WOL_Item
							, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
												CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
													ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
															CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																ELSE WOL.[No_ Completed] END END END
											, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
													WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
													WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
													WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
													WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
							, CHARGE.OHS_day AS Charge_OHS_day
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
						LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
					WHERE WOL.Type = 'CHARGE'
				) T
			) B	
			GROUP BY B.WO_No
		) WOL ON WOL.WO_No = WOH.No_
WHERE YEAR(S.Service_Date) = 2020
	AND S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL')
	AND WOH.service_type IN ('AUDIO', 'COTTON DUST')

UNION ALL
SELECT	'BOOKED'					AS WO_Type
		, C.[Company No_]			AS Company_No
		, C.[Company Name]			AS Company_Name
		, WOH.[Customer No_]		AS Customer_No
		, WOH.[Customer Name]		AS Customer_Name
		, WOH.[Service Address]		AS Service_Address
		, WOH.[Service City]		AS Service_City
		, WOH.[Service State]		AS Service_State
		, WOH.[Service Post Code]	AS Service_Postal_Code
		, RM.name					AS Region_Name
		, WOH.[New Customer]		AS New_Customer
		, WOH.No_					AS WO_No
		, S.WO_Status				AS WO_Status
		, S.Service_Start_Date		AS Service_Start_Date
		, S.Service_End_Date		AS Service_End_Date
		, COALESCE(WOL.WOL_OHS_Days, 0) AS WOL_OHS_Days
		, NULL						AS PREV_WO_No
		, NULL						AS PREV_Service_Start_Date
		, NULL						AS PREV_Service_End_Date
		, NULL						AS PREV_Service_Type
		, NULL						AS PREV_WO_Status
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	LEFT OUTER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
		-- WOL_OHS_Days & WOL_Unit_Days
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
			FROM
			(
				SELECT	WO_No
						, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
								THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
				FROM
				(
					SELECT	WOH.No_ AS WO_No
							, S.WO_Status
							, WOL.Type AS WOL_Type
							, WOL.No_ AS WOL_Item
							, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
												CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
													ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
															CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																ELSE WOL.[No_ Completed] END END END
											, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
													WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
													WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
													WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
													WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
							, CHARGE.OHS_day AS Charge_OHS_day
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
						LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
					WHERE WOL.Type = 'CHARGE'
				) T
			) B	
			GROUP BY B.WO_No
		) WOL ON WOL.WO_No = WOH.No_
WHERE YEAR(S.Service_Date) = 2021
	AND S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'LOST', 'CANCELLED', 'CLOSED')
	AND WOH.service_type IN ('AUDIO', 'COTTON DUST')

UNION ALL
SELECT	'OPEN'						AS WO_Type
		, C.[Company No_]			AS Company_No
		, C.[Company Name]			AS Company_Name
		, WOH.[Customer No_]		AS Customer_No
		, WOH.[Customer Name]		AS Customer_Name
		, WOH.[Service Address]		AS Service_Address
		, WOH.[Service City]		AS Service_City
		, WOH.[Service State]		AS Service_State
		, WOH.[Service Post Code]	AS Service_Postal_Code
		, RM.name					AS Region_Name
		, WOH.[New Customer]		AS New_Customer
		, WOH.No_					AS WO_No
		, S.WO_Status				AS WO_Status
		, S.Service_Start_Date		AS Service_Start_Date
		, S.Service_End_Date		AS Service_End_Date
		, COALESCE(WOL.WOL_OHS_Days, 0) AS WOL_OHS_Days
		, PREV.PREV_WO_No
		, PREV.PREV_Service_Start_Date
		, PREV.PREV_Service_End_Date
		, PREV.PREV_Service_Type
		, PREV.PREV_WO_Status
--SELECT DISTINCT S.WO_Status
FROM dbo.[Examinetics$Work Order Header] WOH
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] PREV_WOH ON PREV_WOH.No_ = WOH.[Prior Work Order No_]
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	LEFT OUTER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
	LEFT OUTER JOIN 
		(	
			SELECT	WOH.[Customer No_]			AS Customer_No
					, WOH.No_					AS PREV_WO_No
					, WOH.[Service Start Date]	AS PREV_Service_Start_Date
					, WOH.[Service End Date]	AS PREV_Service_End_Date
					, WOH.service_type			AS PREV_Service_Type
					, S.WO_Status				AS PREV_WO_Status
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN
					(
						SELECT	WOH1.[Customer No_] AS Customer_No
								, MAX(S1.Service_Date) AS MAX_Service_Date
						FROM dbo.[Examinetics$Work Order Header] WOH1
							INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = WOH1.No_
						WHERE WOH1.service_type IN ('AUDIO', 'COTTON DUST')
							AND S1.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'CANCELLED', 'LOST')
						GROUP BY WOH1.[Customer No_] 
					) M ON M.Customer_No = WOH.[Customer No_]
						AND M.MAX_Service_Date = S.Service_Date
		) PREV ON PREV.Customer_No = WOH.[Customer No_]
		-- WOL_OHS_Days & WOL_Unit_Days
	LEFT OUTER JOIN		(
			SELECT	WO_No
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
			FROM
			(
				SELECT	WO_No
						, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
								THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
				FROM
				(
					SELECT	WOH.No_ AS WO_No
							, S.WO_Status
							, WOL.Type AS WOL_Type
							, WOL.No_ AS WOL_Item
							, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
												CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
													ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
															CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																ELSE WOL.[No_ Completed] END END END
											, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
													WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
													WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
													WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
													WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
							, CHARGE.OHS_day AS Charge_OHS_day
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
						LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
					WHERE WOL.Type = 'CHARGE'
				) T
			) B	
			GROUP BY B.WO_No
		) WOL ON WOL.WO_No = WOH.No_
WHERE YEAR(S.Service_Date) = 2021
	AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'CLOSED', 'BOOKED', 'SERVICED')
	AND WOH.service_type IN ('AUDIO', 'COTTON DUST')
) jobs
left join #TBL_TEMP jl on (jobs.WO_No = jl.WO_No)
where jl.[Lost - Do not include] = 0 or jl.[Lost - Do not include] is null 
  ) x
