DECLARE @ControlID INT
DECLARE @RecordTypeID  INT

SET @ControlID = 40
SET @RecordTypeID = 47

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
DROP TABLE #TMP_CDF_CURRENT;


select top 10 s.ID, s.Employee_ID, s.Record_Date, s.Record_Time, s.Record_Type_ID
into #TMP_CDF_CURRENT
from dbo.EXMCDF_Start s
	inner join dbo.HEARATTCH ha on ha.EMPLOYEE_ID = s.Employee_ID
						and ha.TEST_DATE = s.Record_Date
						and ha.TEST_TIME  =s.Record_Time
where ORG2_id = '100500' 
order by ID desc

		if exists (select  * from tempdb.dbo.sysobjects o
			where o.xtype in ('U')  
		   and o.id = object_id(N'tempdb..##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB'))
			begin
				DROP TABLE ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB;
			end

--      select * from ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB 

		create table ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB (Record_ID bigint, Record_type_id int, employee_id varchar(25), test_date datetime, test_time datetime, page_id varchar(5), description varchar(50), File_Source varchar(2000), ImageData varbinary(max))

		insert into ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB (Record_ID, Record_type_id, EMPLOYEE_ID, Test_Date, Test_Time, Page_id, Description, File_Source)
		select S.ID, 47, ha.EMPLOYEE_ID, ha.Test_Date, ha.Test_Time, ha.Page_id, ha.Description, ha.File_Source 
			from hearattch ha
				join 	#TMP_CDF_CURRENT s 
					on s.employee_id = ha.employee_id
					and s.Record_date = ha.test_date
					and s.Record_time = ha.test_time
					and s.Record_type_id = 47
					and s.ID = (select max(si.ID) from #TMP_CDF_CURRENT Si 
									where s.employee_id = si.employee_id
										and s.Record_Date = si.Record_Date
										and s.Record_Time = si.Record_Time
										and s.Record_type_ID = si.Record_type_ID
								) 
				--where ha.file_source like '%\UNSENT\%'
declare @SQLCMD varchar(max)
DECLARE @MissingImages			bit			; set @MissingImages = 0

		declare @imagepath varchar(2000)

		declare ImageList cursor for 
			select file_source from ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB

		open ImageList

		fetch next from ImageList into @ImagePath 
			while @@Fetch_status = 0 
				begin
					begin try 
					set @SQLCMD = '	update ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB 
									set ImageData = (SELECT BulkColumn 
													FROM OPENROWSET(BULK N''' + @ImagePath + ''', SINGLE_BLOB) AS Document)
									WHERE File_Source = ''' + @ImagePath + ''''

					exec (@SQLCMD)
					
					END TRY
					begin catch	
							set @MissingImages = 1 						
					END catch

					fetch next from ImageList into @ImagePath 
				end

		close ImageList
		deallocate ImageList



		select * from ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB
--select * from dbo.HEARATTCH where FILE_SOURCE like '\\zebi\clients\100500%' order by TEST_DATE desc

select(
select	IA.ImageData as 'Image' 
		, 'Physical Exam' as 'DocumentType'
 		, case 
			when IA.record_type_id = 47 then 'Hearing' 
			when IA.record_type_id = 95 then 'Respiratory'
				else '' end 
					as 'PhysicalType'
	-- select * 
	from ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB as IA
		where IA.Record_id = 2115979
for xml path ('Document'), type , BINARY BASE64 )
FOR XML PATH('Documents'), TYPE 
