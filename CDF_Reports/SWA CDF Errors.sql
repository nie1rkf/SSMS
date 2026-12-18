/*
declare @Output_Name varchar(50); set @Output_Name = 'SWA_FEED_ERRORS'

if  exists	(
				select 1 from EXMCDF_SouthwestAirlines_CDF9 where errorcode <> 0 
					and record_date >= dateadd(day, -90, getdate())
			)
    and 
    exists	(
				-- declare @Output_Name varchar(50); set @Output_Name = 'SWA_FEED_ERRORS'
				select * from EXM_QC_DESTINATION 
				where Output_Server = @@SERVERNAME and Output_Name = @Output_Name and Output_Type = 'Email'
				and getdate() between Start_Date and End_Date 
				and deleted = 0 
---------------
-- FOR TESTING
--update EXM_QC_DESTINATION set EmailTo = null where id = 7 
--update EXM_QC_DESTINATION set EmailTo = 'Chad.Palmer@examinetics.com;Deatra.Martin@examinetics.com;Vanessa.Carter@examinetics.com;Kim.Chick@examinetics.com' where id = 7 
---------------
			)

	begin

		--declare @Output_Name varchar(50); set @Output_Name = 'SWA_FEED_ERRORS'
			DECLARE @EmailSubject varchar(255), @EmailTO varchar(500), @EmailCC varchar(500), @EmailBC varchar(500), @EmailProfileName varchar(255), @EmailFrom varchar(255), @EmailImportance varchar(40), @EmailSensitivity varchar(40)
			select @EmailSubject = EmailSubject
			, @EmailTO = EmailTo
			, @EmailCC = EmailCC
			, @EmailBC = EmailBC
			, @EmailProfileName = EmailProfileName 
			, @EmailFrom = EmailFrom 
			, @EmailImportance = EmailImportance 
			, @EmailSensitivity = EmailSensitivity 
			from EXM_QC_DESTINATION 
				where Output_Server = @@SERVERNAME and Output_Name = @Output_Name and Output_Type = 'Email'
				and getdate() between Start_Date and End_Date 
				and deleted = 0  
		
/*
------------------------------------
			select 
			  @EmailSubject			as '@EmailSubject'
			, @EmailTO 				as '@EmailTO'
			, @EmailCC 				as '@EmailCC'
			, @EmailBC 				as '@EmailBC'
			, @EmailProfileName 	as '@EmailProfileName'
			, @EmailFrom 			as '@EmailFrom'
			, @EmailImportance  	as '@EmailImportance'
			, @EmailSensitivity  	as '@EmailSensitivity'
------------------------------------
*/



			DECLARE @tableHTML  NVARCHAR(MAX) ;

			SET @tableHTML =
				N'<H1><u>Southwest Airlines Client Data Error</u></H1>' +
				N'<H4>The following records have been prevented from being sent to the client. </p>Please make appropriate corrections.</H4>' +
				--N'<H4>' + convert(varchar(128), serverproperty('servername')) + ':' + db_name() +'</H4>' +
				N'<table border="1" >' +  --width=''5000'' 
				N'<tr>'+
				N'<th>Employee_ID</th>' +
				N'<th>Last_Name	</th>' +
				N'<th>First_Name</th>' +
--				N'<th style="width:200">Client</th>' +
				N'<th>Second_ID</th>'+
				N'<th>Test_Type</th>'+
				N'<th>Record_Date</th>'+
				N'<th>Record_Time</th>'+
				N'<th>Batch_ID</th>'+
				N'<th>Error</th>' +    -- style="width:500"
				N'<th>PPE</th>' +	   -- style="width:800"
				N'<th>RptDaysLeft</th>' +	   -- style="width:800"
				N'</tr>' + 
				'<center>' +
				CAST ( ( 
						SELECT  'vertical-align:top {white-space:pre-line}' as "@style"	,
						--'{ white-space:pre }' as "comment()" ,
								 EXM_Employee_ID	  as "td"		    ,  '', 
								 Last_Name		      as "td"				,  '',
								 First_Name		      as "td"				,  '',
								 Second_ID		      as "td"				,  '',
								 Test_type			  as "td"				,  '',
								 Record_Date	      as "td"				,  '',
								 Record_Time          as "td"				,  '',
								 BATCH_ID			  as "td"				,  '',
								 Error			      as "td"				,  '',
								 PPE_DESCRIPTION      as "td"				,  '',
								 90 - datediff(day, Record_Date, getdate())      as "td"				,  ''
								
						--SELECT td = Employee_ID	, '',
						--		td = Last_Name		, '',
						--		td = First_Name		, '',
						--		td = Client			, '',
						--		td = Second_ID		, '',
						--		td = Error			, ''
						  FROM 
						  (

*/
SELECT	SWA.EXM_employee_id  + char(13) + char(10) + '(' + p.EMPLOYMENT_STATUS + ')'    AS Employee_ID
		, COALESCE(SWA.LAST_NAME, '')           AS Last_Name
		, COALESCE(SWA.FIRST_NAME, '')          AS First_Name
		, COALESCE(SWA.CO_EMPLOYEE_ID, '')      AS Second_id
		, RT.Name AS TEST_TYPE
		, COALESCE(CONVERT(DATE, SWA.RECORD_DATE), '')                  AS RECORD_DATE
		, COALESCE(CONVERT(VARCHAR(8), SWA.RECORD_TIME, 114), '')       AS RECORD_TIME
		, COALESCE(SWA.BATCH_ID + ' (' + COALESCE(B.Source_Type, '') + ')' , '') AS BATCH_ID
		, CASE WHEN SWA.ErrorCode & 1  = 1       THEN '[Bad or Duplicated Second_ID] ' ELSE '' END + 
			CASE WHEN SWA.ErrorCode & 8  = 8       THEN '[No Course Found (check mask or clearance level)] ' ELSE '' END +
			CASE WHEN SWA.ErrorCode & 16 = 16      THEN '[BATCH_ID ERROR] ' ELSE '' END AS ERROR
		, SWA.ErrorCode
				--, swa.Record_type_id 
		, CASE	WHEN SWA.Record_type_id = 95 and SWA.ErrorCode & 8 = 8
				THEN 'PPE_ID:' + COALESCE(SWA.PPE_ID, '') + CHAR(13) + CHAR(10) + '[' + COALESCE(PPE.DESCRIPTION, '') + ']' 
				ELSE '' END AS PPE_DESCRIPTION
		, 365 - DATEDIFF(DAY, SWA.RECORD_DATE, GETDATE()) AS RptDaysLeft
FROM dbo.EXMCDF_SouthwestAirlines_CDF14 SWA 
	INNER JOIN  dbo.EXMCDF_Record_Type RT ON RT.ID = SWA.Record_type_id
	LEFT OUTER JOIN dbo.BATCH B ON B.BATCH_ID = SWA.BATCH_ID 
	LEFT OUTER JOIN dbo.PPE ON PPE.PPE_ID = SWA.PPE_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = SWA.EXM_Employee_ID
WHERE ErrorCode <> 0 
      AND SWA.RECORD_DATE >= DATEADD(day, -365, GETDATE())
	  AND P.EMPLOYMENT_STATUS = 'Active'
ORDER BY COALESCE(CONVERT(DATE, SWA.RECORD_DATE), '') DESC								
/*			  
							) T1
							ORDER BY Last_name, First_Name	
						  FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX) ) +
				N'</table>'+
				N'<i>' + convert(varchar(128), (select count(*) from EXMCDF_SouthwestAirlines_CDF9 where errorcode <> 0 and record_date >= dateadd(day, -90, getdate()) )   ) +'</i></p>' + 
				N'<i>' + convert(varchar(128), serverproperty('servername')) + ':' + db_name() +'</i>' 
				;

				set @tableHTML = replace(@tableHTML , '<td>', '<td { white-space:pre-line }>')
				-- select @tableHTML


				select @tableHTML 



				exec msdb.dbo.sp_send_dbmail 
				@profile_name = @EmailProfileName 
				--, @recipients =  @EmailTO
				--, @copy_recipients = @EmailCC
				, @blind_copy_recipients = @EmailBC
				, @from_address = @EmailFrom 
				, @subject = @EmailSubject
				, @body = @tableHTML
				, @body_format = 'HTML' 
				, @importance = @EmailImportance
				, @sensitivity = @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
				--,  @attach_query_result_as_file = 1
				--, @query_attachment_filename = 'ErrorList.csv'  
*/