select	distinct ClientCode, ORG9_ID, ORG9_NAME
from dbo.EXM_EMPLOYEE_FEED_112936 
where LOG_ID = (select max(id) from dbo.EXM_EMPLOYEE_FEED_LOG_112936)
and ORG9_ID is null

select *
from
(
select [Company No_] AS NAV_Company_No
		, No_ AS NAV_Customer_No
		, Name AS NAV_Customer_Name
		, NULLIF(Client_Code, '') AS NAV_Client_Code
		, Inactive AS NAV_Inactive
		, regulatory_agency AS NAV_Reg_Agency
		, Address AS NAV_Address
		, City AS NAV_City
		, County AS NAV_State
		, [Post Code] AS NAV_ZIPCode
		--, t.ClientCode, t.ORG9_ID, t.ORG9_NAME
from EXM_NAVISION.dbo.Examinetics$Contact
where [Company No_] = '112936'
	and Type = 2
) c
	full outer join 
		(
			select	distinct ORG2_ID AS FEED_Company_No
					, ORG9_ID AS FEED_Customer_No
					, ORG9_NAME AS FEED_Customer_Name
					, 0 AS FEED_Inactive
					, ClientCode  AS FEED_Client_Code
					, REG_AGENCY AS FEED_Reg_Agency
					, ORG9_ADDRESS1 AS FEED_Address
					, ORG9_CITY AS FEED_City
					, ORG9_STATE AS FEED_State
					, ORG9_ZIPCODE AS FEED_ZIPCode
			from dbo.EXM_EMPLOYEE_FEED_112936 
			where LOG_ID = (select max(id) from dbo.EXM_EMPLOYEE_FEED_LOG_112936)
	) t on t.FEED_Customer_No = c.NAV_Customer_No  collate Latin1_General_100_CI_AS
		and t.FEED_Company_No = c.NAV_Company_No collate Latin1_General_100_CI_AS
order by NAV_Customer_Name
		--AND COALESCE(T.FEED_Client_Code, '') <> COALESCE(C.NAV_Client_Code, '') collate Latin1_General_100_CI_AS

	--and (left(c.Client_Code, 1) <> 'M' and left(c.Client_Code, 1) <> 'O')
	--and c.Client_Code <> ''
	--AND C.Inactive = 0
	--AND CHARINDEX('|', C.Client_Code) > 0
	--AND (LEN(C.Client_Code) > 7
	 --AND C.No_ IN ('290577', '255416')
	 and c.Client_Code in ('O107064', 'M100160')
--AND T.ORG9_ID IS NULL

order by Name

update dbo.EXM_EMPLOYEE_FEED_112936
set ORG9_ID = '291839'
where LOG_ID = (select max(id) from dbo.EXM_EMPLOYEE_FEED_LOG_112936)
and ClientCode = 'O107064'


--select *
--from EXM_NAVISION.dbo.Examinetics$Contact
--where [Company No_] = '112936'
--and CHARINDEX  ('Redstone', No_) > 0

--UPDATE  EXM_NAVISION.dbo.Examinetics$Contact SET Client_Code= 'M100051' WHERE NO_ = '290577'	
--UPDATE  EXM_NAVISION.dbo.Examinetics$Contact SET Client_Code= 'O107320' WHERE NO_ = '290628'	
--UPDATE  EXM_NAVISION.dbo.Examinetics$Contact SET Client_Code= 'O107282' WHERE NO_ = '290612'	
--UPDATE  EXM_NAVISION.dbo.Examinetics$Contact SET Client_Code= 'O107290' WHERE NO_ = '290626'	




