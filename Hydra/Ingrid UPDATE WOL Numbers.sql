use EXM_NAVISION
declare @parm_wo varchar(20)
declare @parm_no	int

set @parm_wo = '788903'
set @parm_no = 3

select [Line No_], Type, no_, Description, * from dbo.[Examinetics$Work Order Line] where [Work Order No_] = @parm_wo

update dbo.[Examinetics$Work Order Line] 
set --[No_ Scheduled]	= @parm_no
	 --[No_ Serviced]	= @parm_no
	 --, invoice_ready		= @parm_no
	 --, [No_ Completed]	= @parm_no
	[No_ Completed] = invoice_ready
	--, [No_ Invoiced]	= @parm_no
where [Work Order No_]	= @parm_wo
--and [Line No_] = 40000	  
and [No_ Completed] = 0

--select [Credit Limit (LCY)], credit_hold_reason, *
--from dbo.Examinetics$Customer
--where no_ = '238181'

--update dbo.Examinetics$Customer
--set [Credit Limit (LCY)] = .01
--where no_ = '238181'


