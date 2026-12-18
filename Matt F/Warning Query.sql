select	[Primary Key Field 1 Value] AS WO_No
		, CONVERT(DATETIME, CONVERT(DATE,[Date and Time])) AS ChangeDate
		, REPLACE([User ID], 'TPA\', '') AS CSC
		, CASE [Field No_]
			WHEN 6090 THEN 'Warning'
			WHEN 6091 THEN 'Warning Reason'
			WHEN 6092 THEN 'Warning Date'
			WHEN 6093 THEN 'Warning ChkdBy'	END AS Description
		, [New Value]
from dbo.[Examinetics$Change Log Entry]
where year([Date and Time]) >= 2024
	--and CONVERT(DATETIME, CONVERT(DATE,[Date and Time])) between '2/1/2025' and '2/28/2025'
	and [Table No_] = 50006
	and [Field No_] IN (6090, 6091, 6092, 6093)
	AND [New Value] <> ''
	and [Field No_] = 6091
	and  [Primary Key Field 1 Value] in ('677207')
order by CONVERT(DATETIME, CONVERT(DATE,[Date and Time]))