select	cus.No_ as Customer_No
		, cus.Name as Customer_Name
		, cus.Address as Customer_Address
		, cus.City as Customer_City
		, cus.County as Customer_State
		, cus.[Post Code] as Customer_ZipCode
		, c.No_ as BillTo_No
		, c.Name as BillTo_Name
		, c.Address as BillTo_Address
		, c.City as BillTo_City
		, c.County as BillTo_State
		, c.[Post Code] as BillTo_ZipCode
from dbo.Examinetics$Customer cus
	inner join dbo.Examinetics$Contact c on c.No_ = cus.[Billing Contact No_]
where cus.company_no = '112936'
	and cus.Inactive = 0