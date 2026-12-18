select  c.No_ as Customer_No
		, c.Name as Customer_Name
		, c.[Facility No_] as Customer_FacilityNo
		, (select name from dbo.Examinetics$Contact where No_ = c.[Facility No_]) as Division_Name
		, c.hierarchy_parent AS Customer_Hierarchy
		, con.No_ as Contact_No
		, con.Name AS Contact_Name
		, con.[Facility No_] AS Contact_FacilityNo
		, (select name from dbo.Examinetics$Contact where No_ = con.[Facility No_]) as Division_Name
		, con.hierarchy_parent AS Contact_Hierarchy
		, c.[Company No_] + 'Z' + c.[Facility No_] + 'A' + con.No_ as NEW_Contact_Hierarchy
--update con
--set con.hierarchy_parent = c.[Company No_] + 'Z' + c.[Facility No_] + 'A' + con.No_
--	, con.[Facility No_] = c.[Facility No_]
from dbo.Examinetics$Contact C
	inner join dbo.Examinetics$Customer CUS
			inner join dbo.Examinetics$Contact con on con.No_ = cus.[Site Contact No_]
		on CUS.No_ = c.No_

where c.[Company No_] = '112936'
and c.Type = 2
--and c.No_ = '256217'
--and c.[Facility No_] = '296477'
and c.[Facility No_] <> con.[Facility No_]

--select * from dbo.Examinetics$Contact where No_ = '294847'