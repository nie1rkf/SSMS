UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
SET [Service Start Date] = '6/1/2023'
	, [Service End Date] = '9/30/2023'

--select [Service Start Date] 
--	   , [Service End Date] 
--	   , *
--from EXM_NAVISION.dbo.[Examinetics$Work Order Header]
WHERE No_ IN (
 '660931'
, '661048'
, '661197'
, '661277'
, '661431'
, '661432'
, '661433'
, '661434'
)		 

