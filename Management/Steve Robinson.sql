select	Panel_No			
		, Panel_Description
		, count(WO_No) as WO_Count
		, convert(int, sum(coalesce(No_Completed, 0)))	AS No_Completed
		, sum(coalesce([Respirator], 0))			AS [Respirator]
		, sum(coalesce([Hazardous Material], 0))	AS [Hazardous Material]
		, sum(coalesce([Emergency Response], 0))	AS [Emergency Response]
		, sum(coalesce([Hexavalent Chromium], 0))	AS [Hexavalent Chromium]
from
(
select	x.WO_No			
		, x.WOL_Type			
		, x.Panel_No			
		, ltrim(rtrim(x.Panel_Description)) as Panel_Description
		, x.No_Completed		
		, r1.description
		, r1.Panel_ID
		, r1.ct
from
(
	SELECT	distinct WOH.No_		AS WO_No									
			, WOL.Type				AS WOL_Type									
			, WOL.no_				AS Panel_No									
			, WOL.Description		AS Panel_Description											
			, WOL.[No_ Completed]	AS No_Completed												
			--, T.test_no				AS Test_No									
			--, T.name				AS Test_Name	
	FROM dbo.[Examinetics$Work Order Header] WOH															
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL 														
				INNER JOIN dbo.Examinetics$panel P												
						INNER JOIN dbo.Examinetics$panel_line PL 										
								INNER JOIN dbo.Examinetics$test T ON T.test_no = PL.test_no								
																--AND T.dp_table = 'RESPFIT'
					ON PL.panel_no = P.panel_no											
			ON WOL.No_ = P.panel_no													
																
		ON WOL.[Work Order No_] = WOH.No_														
			AND WOL.Type = 'PANEL'													
			AND WOL.[No_ Completed] > 0													
		INNER JOIN dbo.uv_WO_Status S on S.WO_No = WOH.No_														
	WHERE YEAR(S.Service_Date) = 2022															
		AND WOH.service_type = 'MMP'														
		AND S.WO_Status = 'CLOSED'
		and t.test_no in ('3060', '3100', '3110', '3130')
		--and woh.no_ = '594906'
		--and T.name in ('Clearance: Respirator', 'Clearance: Hexavalent Chromium', 'Clearance: Hazmat', 'Clearance: Emergency Response')
) X
	INNER JOIN															
		(														
			SELECT	B.WO_No	
					, EX.description
					, ee.Panel_ID
					, COUNT(*) AS CT											
			FROM DataPipe_PROD.dbo.EXM_Clearance C	
				INNER JOIN DataPipe_PROD.dbo.EXM_Options EX ON EX.option_id = C.Review_Category_ID
														AND EX.option_type = 'MED_RVW_CATEGORIES'
														AND EX.option_id IN ('2', '13', '8', '6')
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID												
				INNER JOIN DataPipe_PROD.dbo.EXM_EmployeeEvents EE ON EE.Employee_ID = c.EMPLOYEE_ID
										AND EE.Event_ID = B.WO_No
			GROUP BY B.WO_No
					, EX.description
					, ee.Panel_ID
		) R1 ON R1.WO_No = X.WO_No COLLATE Latin1_General_100_CI_AS	
		and r1.Panel_ID = x.Panel_No COLLATE Latin1_General_100_CI_AS	
) x1
pivot (avg(ct) for description in ([Respirator], [Hazardous Material], [Emergency Response], [Hexavalent Chromium])) p
group by Panel_No			
		, Panel_Description



			--SELECT	B.WO_No	
			--		, EX.description
			--		, ee.Panel_ID
			--		, c.Review_Category_ID
			--		, count(c.Employee_ID) ct
			--FROM DataPipe_PROD.dbo.EXM_Clearance C	
			--	INNER JOIN DataPipe_PROD.dbo.EXM_Options EX ON EX.option_id = C.Review_Category_ID
			--											AND EX.option_type = 'MED_RVW_CATEGORIES'
			--											AND EX.option_id IN ('2', '13', '8', '6')
			--	INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID												
			--	INNER JOIN DataPipe_PROD.dbo.EXM_EmployeeEvents EE ON EE.Employee_ID = c.EMPLOYEE_ID
			--							AND EE.Event_ID = B.WO_No
			--	where b.WO_No = '594906'
			--group by B.WO_No	
			--		, EX.description
			--		, ee.Panel_ID
			--		, c.Review_Category_ID
			--		order by ee.Panel_ID