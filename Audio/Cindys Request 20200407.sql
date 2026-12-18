
--SELECT	B.WO_No
--		, H.TEST_DATE
--		, COUNT(H.EMPLOYEE_ID) AS TEST_CT
--FROM DataPipe_PROD.dbo.HEARING H
--	INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
--	INNER JOIN
--		(
		select *
		from
		(
			SELECT	WOH.No_ AS WO_No
					, WOH.[Service Start Date]
					, WOH.[Service End Date]
					, DATEDIFF(DAY, WOH.[Service Start Date], WOH.[Service End Date]) + 1 AS DIFF
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND WOL.Type = 'PANEL' 
													AND WOL.No_ = '00001'
			WHERE YEAR(S.Service_Date) = 2019
				AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
				AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		) x
		where diff > 5
			--AND S.WO_Status <> 'CLOSED'
--		) N ON N.WO_No = B.WO_No COLLATE Latin1_General_100_CI_AS
--GROUP BY B.WO_No
--		, H.TEST_DATE
--HAVING COUNT(H.EMPLOYEE_ID) < 60

-- All 12862
-- >= 80 - 1303
-- BETWEEN 60 AND 79 - 1489
-- < 60 - 10070

-- All - 8424
-- 1 and 2 - 7100
-- 3 and 5 = 1289
-- > 5 = 35
