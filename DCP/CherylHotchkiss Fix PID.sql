SELECT *
from [Imports].[dbo].[HDTU_Data_Element_Responses]
where BatchCust1 = '4867903'
and Document_ID = 439796

 update [Imports].[dbo].[HDTU_Data_Element_Responses]
 set PID = 4235
  where Document_ID = 439796

