USE [DataPipe_PROD]
GO

/****** Object:  View [dbo].[EXMCDF_START_STATUS]    Script Date: 9/16/2026 8:31:53 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO






CREATE VIEW [dbo].[EXMCDF_START_STATUS]
as
select 
  s.ID START_RECORD_ID
, case when s.id = ls.LastID then 1 else 0 end as isLastStartRecord
, case when LSx.id is not null and s.id <= LSx.ID then 1 else 0 end as isRetiredStartRecord
, case when LSx.id is null or s.id > LSx.ID then 1 else 0 end as isLiveStartRecord
, case when s.id < ls.LastID then 1 else 0 end as isSuperseded 
, case when p.EMPLOYEE_ID is null then 1 else 0 end as isPersDeleted
, case when getdate() > s.Log_DateTime + c.Send_Delay then 1 else 0 end as isDelayExpired
--, s.employee_id, S.record_date, S.record_time, S.record_type_id, coalesce(S.itemreference, '') itemreference
, row_number() over(partition by s.employee_id, S.record_date, S.record_time, S.record_type_id, coalesce(S.itemreference, ''), c.id order by s.id asc, SLRL.ID asc) FIFO_RANK
, row_number() over(partition by s.employee_id, S.record_date, S.record_time, S.record_type_id, coalesce(S.itemreference, ''), c.id order by s.id desc, SLRL.ID desc ) LIFO_RANK
, c.ID CDF_ID
, c.Name
, c.Start_Date
, c.End_Date
--, getdate() - c.Send_Delay MovingDelay
, datediff(hour, '19000101', c.Send_Delay) SendDelayHours
, coalesce(SLRLTERM.isTerminal, 0) as isTerminal 
, coalesce(SLRLTERM.RecordExecuteDesc, '') as RecordExecuteDesc 
, SLRL.ID   'SLRL_ID'
, SLRL.Record_Execute_Status
, SLRLE.ID  'SLRLE_ID'
, slrle.Start_DateTime 'ExecuteDateTime'
, SLRLE.Execute_Status
, case when SLRLID.LastID = SLRL.ID then 1 else 0 end as isLastRecordLogForStart
, S.[Employee_ID], S.[Record_Date], S.[Record_Time]
, coalesce(S.itemreference, '') itemreference
--, S.[ItemReference]
, S.[ORG2_id], S.[org9_id]
, S.[Record_Type_ID]
, S.[Record_Status_ID] ActionID
, LSS.Name ActionName
, S.[Log_DateTime]
, S.[Log_UserName]
, S.[LOG_HOSTNAME]

, LST.Name RecordTypeName
, CRT.ID ControlRecordTypeID
, LSx.ID LastSentStartID
, slrl.FileName

--, SLRL.ID LastRecordLogID
--, SLRLE.ID LastExecuteLogID
--, CRT_R.ReportName 
--, ( select case when SLRL.Record_Execute_Status = 0 or sum(TERMINAL) > 0 then 1 else 0 end  from EXMCDF_RECORD_EXECUTE_STATUS es
--		where SLRL.Record_Execute_Status & ES.ID = ES.ID ) as isTerminal
--, case when SLRL.Record_Execute_Status = 0 then 'COMPLETE'
--		when SLRL.Record_Execute_Status > 0 then 
--		( select '[' + Description + ']' as "data()" from EXMCDF_RECORD_EXECUTE_STATUS es
--		where SLRL.Record_Execute_Status & ES.ID = ES.ID for xml path('')) 
--		else ''  
--	end 
--	as RecordExecuteDesc
-- select *
-- select S.ID , C.ID CDF_ID, lSx.id
from 
EXMCDF_Start s 
join EXMCDF_Record_Status LSS on LSS.id = S.Record_Status_ID 
join EXMCDF_Record_Type LST on LST.id = S.Record_Type_ID
left outer join personnel p on p.EMPLOYEE_ID = S.employee_id
--left outer join EXMCDF_START_NOTATION sn on sn.Record_ID = s.id
join EXMCDF_CONTROL c 
		join EXMCDF_Control_Record_Type crt on crt.control_id = c.id --and crt.Record_Type_ID = 47
		join EXMCDF_Record_Type crtrt on crtrt.id = crt.Record_type_id 
		join EXMCDF_Control_Facility crf on crf.Control_id = c.ID
--		left outer join EXMCDF_Control_Record_Type_Report CRT_R on CRT_R.CRT_ID = CRT.ID  and Active = 1
		join EXMCDF_Destination CD 	on C.Destination_ID = CD.id 
	on c.client_org2 = S.org2_id 
	and crt.Record_type_id = S.record_type_id
	and (crf.org9_id = 'ALL' or crf.org9_id = S.org9_id)
	-- and s.record_Date >= c.Start_Date -- remove this filter to show all records that get logged 
left outer join -- LSx Latest SENT or Terminal Start Record
(
	select max(S1.id) ID, S1.employee_id, S1.record_date, S1.record_time, S1.record_type_id, coalesce(S1.itemreference, '') itemreference, CDF_ID
	from exmcdf_start S1
		join EXMCDF_Record_Log rl1 
			join EXMCDF_Execute_Log el1 on el1.id = rl1.Execute_Log_ID
		on s1.id = rl1.Record_id
		and rl1.id =	(
							select max(RL2.id) 
							from EXMCDF_Record_Log RL2 
							join EXMCDF_Execute_Log el2 on el2.id = rl2.Execute_Log_ID  
							where rl2.Record_id = rl1.Record_id and el2.CDF_ID = el1.CDF_ID
						) 
	where 
	(
		rl1.Record_Execute_Status = 0 
		or rl1.Record_Execute_Status & (select sum(id) from EXMCDF_RECORD_EXECUTE_STATUS where Terminal = 1) > 0 -- 20180925 was 1 
	)
	and el1.Execute_Status = 0 
	group by s1.employee_id, s1.record_date, s1.record_time, s1.record_type_id, coalesce(s1.itemreference, ''), CDF_ID
) LSx -- 
	on  LSx.Employee_ID = S.Employee_ID 
	and LSx.Record_Type_ID = S.Record_Type_ID 
	and LSx.Record_Date = S.Record_Date 
	and LSx.Record_Time = S.Record_Time 
	and coalesce(LSx.ItemReference, '') = coalesce(S.ItemReference, '') 
	and c.id = LSx.CDF_ID

left outer join -- LS Latest Start Record
(
	select max(S1.id) LastID, S1.employee_id, S1.record_date, S1.record_time, S1.record_type_id, coalesce(S1.itemreference, '') itemreference
	from exmcdf_start S1
	group by 		s1.employee_id, s1.record_date, s1.record_time, s1.record_type_id, coalesce(s1.itemreference, '')
) LS
	on  LS.Employee_ID = S.Employee_ID 
	and LS.Record_Type_ID = S.Record_Type_ID 
	and LS.Record_Date = S.Record_Date 
	and LS.Record_Time = S.Record_Time 
	and coalesce(LS.ItemReference, '') = coalesce(S.ItemReference, '') 





left outer join EXMCDF_Record_Log SLRL -- Latest Start Record's Latest Record Log 
		left outer join (select record_id, max(ID) LastID from EXMCDF_Record_Log group by Record_id) SLRLID on  SLRLID.LastID = SLRL.ID -- SLRLID.Record_id = SLRL.Record_id -- 
		join EXMCDF_Execute_Log SLRLE on SLRL.Execute_Log_ID = SLRLE.ID and SLRLE.Execute_Status = 0 
		left outer join 
		(
			select RL.ID RL_ID, RL.Record_Execute_Status
				,
				(
					select case when RL.Record_Execute_Status = 0 or sum(TERMINAL) > 0 then 1 else 0 end  
					from EXMCDF_RECORD_EXECUTE_STATUS es
					where RL.Record_Execute_Status & ES.ID = ES.ID 
				) as isTerminal
				, case when rl.Record_Execute_Status = 0 then 'COMPLETE'
						when rl.Record_Execute_Status <> 0 then 
						( select '[' + Description + ']' as "data()" from EXMCDF_RECORD_EXECUTE_STATUS es
						where RL.Record_Execute_Status & ES.ID = ES.ID for xml path('')) 
						else ''  
					end 
					as RecordExecuteDesc
			from EXMCDF_Record_Log RL 
		) SLRLTERM on SLRLTERM.RL_ID = SLRL.ID 	
	on SLRL.Record_id = s.id 
	and SLRLE.CDF_ID = c.id 


--where s.Employee_ID = '14483017'





GO


