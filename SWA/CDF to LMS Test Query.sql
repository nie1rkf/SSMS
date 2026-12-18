
select top 1000 s.ID, s.Employee_ID, s.Record_Date, s.Record_Time, s.Log_DateTime, s.Log_UserName
		, rl.*
		, el.*
	from dbo.EXMCDF_START s
		inner join dbo.EXMCDF_Control c on c.Client_Org2 = s.ORG2_id
		left outer join dbo.EXMCDF_Record_Log RL on RL.Record_id = S.ID
		left outer join dbo.EXMCDF_Execute_Log EL on EL.ID = RL.Execute_Log_ID
	--where c.id = 37
	--	and s.Record_Type_ID = 47
		--and el.Start_DateTime >= '1/1/2026'
		--and  rl.FileName like '%mercator%'
		where  s.Employee_ID in ( '22696219')
		order by s.Record_Date
		--and s.Record_Date = '2025-02-27 00:00:00.000'
	--and rl.Execute_Log_ID = 87411
	--and rl.FileName is not null
--order by rl.FileName

\\mercator\CDF\OutGoing\Tyson\Examinetics_Audio_20260930_020646263.csv

select DISTINCT s.ID, s.Record_Date, s.Record_Time, s.Log_DateTime, s.Log_UserName
--, rl.*, el.*
from dbo.EXMCDF_START s
	inner join dbo.EXMCDF_Control c on c.Client_Org2 = s.ORG2_id
	--inner join dbo.EXMCDF_Record_Log RL on RL.Record_id = S.ID
	--inner join dbo.EXMCDF_Execute_Log EL on EL.ID = RL.Execute_Log_ID
where c.id = 40
	and s.Record_Type_ID = 47
	and s.Log_DateTime between '2024-09-18 05:15:20.760' and '2024-10-01 00:00:00.000'
ORDER BY s.Log_DateTime


--INSERT INTO dbo.EXMCDF_Start ([Employee_ID], [Record_Date], [Record_Time], [ItemReference], [ORG2_id], [org9_id], [Record_Type_ID], [Record_Status_ID], [Log_DateTime], [Log_UserName], [LOG_HOSTNAME])
	SELECT DISTINCT s.[Employee_ID]
			, S.[Record_Date]
			, S.[Record_Time]
			, S.[ItemReference]
			, S.[ORG2_id]
			, S.[org9_id]
			, S.[Record_Type_ID]
			, S.[Record_Status_ID]
			--, s.*
			, DATEADD(DAY, -2, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AS [Log_DateTime]
			, 'REQUEUE_RFRAIN' AS [Log_UserName]
			, 'CORP-PF3TRH9K [10.10.3.69]' AS [LOG_HOSTNAME]
	FROM dbo.EXMCDF_Start S
		INNER JOIN
			(
				SELECT Employee_ID
						/*, Record_Date, Record_Time*/
						, MAX(ID) AS MAX_ID
				FROM dbo.EXMCDF_Start
				GROUP BY Employee_ID/*, Record_Date, Record_Time*/
			) M ON M.MAX_ID = S.ID
	WHERE -- Record_Status_ID = 2
	S.Employee_ID in (
 '24679903'  
)

select * from dbo.EXM_EMPLOYEE_MERGE_LOG where Destin_EMPLOYEE_ID = '14787936'
select * from dbo.hearing where employee_id = '15734675'

select * FROM dbo.EXMCDF_Start where Employee_ID = '16161889'
