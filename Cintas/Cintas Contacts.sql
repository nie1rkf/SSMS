select c.No_ as [No.]					
		, c.Name as [Contact Name]			
		, c.[Search Name] as [Search Name]			
		, c.Source			
		, c.[E-Mail]			
		, c.[Search E-Mail] as [Search E-Mail]			
		, c.[E-Mail 2]			
		, c.[Secondary e-Mail Address]			
		, cl.[Company No_] as [Company No]			
		, cl.[Company Name] as [Company Name]			
		, c.[Facility No_] as [Facility No]			
		, f.Name		as [Facility Name]
		, f.Address			as [Facility Address]
		, f.City			as [Facility City]
		, f.County			as [Facility State]
		, f.[Post Code]		as [Facility Zip]
		, c.CTAS_Loc		as CTAS_Location	
		, c.CTAS_Rep		as [Partner Salesperson]	
		, c.CTAS_Email		as [Partner Salesperson Email]	
		, c.CTAS_GM			as [Partner GM]
		, c.CTAS_GM_Email	as [Partner GM Email]		
					
from dbo.Examinetics$Contact c					
	left outer join dbo.Examinetics$Contact f 				
			inner join dbo.Examinetics$Contact cl on cl.No_ = f.[Company No_]		
		on f.No_ = c.[Facility No_]			
where c.name like '%cintas%'					
and c.Type = 1					
and c.Inactive = 0			
and c.[Facility No_]  = '296831'

select cus.No_, cus.Name, c.no_, c.name, c.[E-Mail], c.[Search E-Mail]
from dbo.Examinetics$Customer cus
	inner join dbo.Examinetics$Contact c on c.no_ = cus.[Billing Contact No_]
where cus.Source like '%cintas%'	
and cus.Inactive = 0		
--and c.Name not like '%cintas%'	
and c.Name like '%cintas%'	

