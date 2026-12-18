declare @PARM_WO	varchar(20)
set @PARM_WO = '371180'

SELECT	[Work Order No_]				AS WO_No
		, Description					AS Charge_Description
		, CONVERT(INT, [No_ Scheduled])	AS No_Scheduled
		, CONVERT(INT, Amount)			AS Amount
FROM dbo.[Examinetics$Work Order Line]
WHERE Type = 'CHARGE'
	and [Work Order No_] = @PARM_WO
ORDER BY Description
