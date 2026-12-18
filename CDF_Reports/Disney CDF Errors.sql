/*

declare @Output_Name varchar(50); set @Output_Name = 'Check Disney'

if exists	(
				select 1
				FROM	(
				
				
						SELECT DISTINCT 'SPIRO' TEST
						, convert(varchar(10), test.EXM_EMPLOYEE_ID) Employee_id
						, convert(varchar(15), test.LAST_NAME) Last_Name
						, convert(varchar(15), test.FIRST_NAME) First_Name
						, convert(varchar(15), test.CO_EMPLOYEE_ID) Second_id 
						, convert(varchar(8), test.batch_id) Batch_id
						, convert(varchar(8), test.WO_NO) WO_NO
						, CASE WHEN LEN(test.CO_EMPLOYEE_ID) > 8 THEN 'SECOND_ID EXCEEDS 8 DIGITS' 
							WHEN LEN(test.CO_EMPLOYEE_ID) = 0 THEN 'SECOND_ID MISSING'
							ELSE '' END ERROR
						-- select * 
						FROM [EXMCDF_DISNEY_SPIROMETRY_V2] test
						WHERE pers_org2_id = '112096' AND (COALESCE(co_employee_id, '') = '' or LEN(co_employee_id) > 8)
						UNION 
						SELECT DISTINCT 'RESPFIT' TEST
						, convert(varchar(10), test.EXM_EMPLOYEE_ID) Employee_id
						, convert(varchar(15), test.LAST_NAME) Last_Name
						, convert(varchar(15), test.FIRST_NAME) First_Name
						, convert(varchar(15), test.CO_EMPLOYEE_ID) Second_id 
						, convert(varchar(8), batch_id) Batch_id
						, convert(varchar(8), WO_NO) WO_NO
						, CASE WHEN LEN(test.CO_EMPLOYEE_ID) > 8 THEN 'SECOND_ID EXCEEDS 8 DIGITS' 
							WHEN LEN(test.CO_EMPLOYEE_ID) = 0 THEN 'SECOND_ID MISSING'
							ELSE '' END ERROR
						-- select * 
						FROM [dbo].[EXMCDF_DISNEY_RESPFIT_V2] TEST
						WHERE pers_org2_id = '112096' AND (COALESCE(co_employee_id, '') = '' or LEN(co_employee_id) > 8)
						UNION 
						SELECT DISTINCT 'AUDIO' TEST
						, convert(varchar(10), test.EXM_EMPLOYEE_ID) Employee_id
						, convert(varchar(15), test.LAST_NAME) Last_Name
						, convert(varchar(15), test.FIRST_NAME) First_Name
						, convert(varchar(15), test.CO_EMPLOYEE_ID) Second_id 
						, convert(varchar(8), test.batch_id) Batch_id
						, convert(varchar(8), test.WO_NO) WO_NO
						, CASE WHEN LEN(test.CO_EMPLOYEE_ID) > 8 THEN 'SECOND_ID EXCEEDS 8 DIGITS' 
							WHEN LEN(test.CO_EMPLOYEE_ID) = 0 THEN 'SECOND_ID MISSING'
							ELSE '' END ERROR
						-- select * 
						FROM [dbo].[EXMCDF_DISNEY_AUDIO_V2] TEST WHERE pers_org2_id = '112096' AND (COALESCE(co_employee_id, '') = '' or LEN(co_employee_id) > 8)

				
				) T1
			)
    AND 
    exists	(
				select * FROM EXM_QC_DESTINATION 
				WHERE Output_Server = @@SERVERNAME AND Output_Name = @Output_Name AND Output_Type = 'Email'
				AND getdate() between Start_Date AND END_Date 
				AND deleted = 0 
			)


	begin

		--declare @Output_Name varchar(50); set @Output_Name = 'Check Disney'
			DECLARE @EmailSubject varchar(255), @EmailTO varchar(500), @EmailCC varchar(500), @EmailBC varchar(500), @EmailProfiLEName varchar(255), @EmailFROM varchar(255), @EmailImportance varchar(40), @EmailSensitivity varchar(40)
			select @EmailSubject = EmailSubject
			, @EmailTO = EmailTo
			, @EmailCC = EmailCC
			, @EmailBC = EmailBC
			, @EmailProfiLEName = EmailProfiLEName 
			, @EmailFROM = EmailFROM 
			, @EmailImportance = EmailImportance 
			, @EmailSensitivity = EmailSensitivity 
			FROM EXM_QC_DESTINATION 
				WHERE Output_Server = @@SERVERNAME AND Output_Name = @Output_Name AND Output_Type = 'Email'
				AND getdate() between Start_Date AND END_Date 
				AND deleted = 0  
*/
			
/*
------------------------------------
			select 
			  @EmailSubject			as '@EmailSubject'
			, @EmailTO 				as '@EmailTO'
			, @EmailCC 				as '@EmailCC'
			, @EmailBC 				as '@EmailBC'
			, @EmailProfiLEName 	as '@EmailProfiLEName'
			, @EmailFROM 			as '@EmailFROM'
			, @EmailImportance  	as '@EmailImportance'
			, @EmailSensitivity  	as '@EmailSensitivity'
------------------------------------
*/

	
/*			DECLARE @tableHTML  NVARCHAR(MAX) ;

			SET @tableHTML =
				N'<H1><u>DISNEY Data Error</u></H1>' +
				N'<H4>The following records have been prevented FROM being sent to the client. </p>Please make appropriate corrections.</H4>' +
				--N'<H4>' + convert(varchar(128), serverproperty('servername')) + ':' + db_name() +'</H4>' +
				N'<table border="1">' +
				N'<tr>'+
				N'<th>TEST</th>' +
				N'<th>Employee ID</th>' +
				N'<th>Last Name</th>' +
				N'<th>First Name</th>' +
				N'<th>Second ID</th>'+
				N'<th>Batch ID</th>' +
				N'<th>Work Order</th>' +
				N'<th>Error</th>' +
				N'</tr>' + 
				--'<center>' +
				CAST ( ( 
						SELECT  'vertical-align:top'	as "@style"	,
								 TEST					as "td"		,  '', 
								 Employee_id			as "td"		,  '',
								 Last_Name				as "td"		,  '',
								 First_Name				as "td"		,  '',
								 Second_id 				as "td"		,  '',
								 Batch_id				as "td"		,  '',
								 WO_NO					as "td"		,  '',
								 ERROR					as "td"		,  ''
						--SELECT td = Employee_ID	, '',
						--		td = Last_Name		, '',
						--		td = First_Name		, '',
						--		td = Client			, '',
						--		td = Second_ID		, '',
						--		td = Error			, ''
						  FROM 
						  (

*/
SELECT	TEST
		, Employee_ID
		, Last_Name
		, First_Name
		, Second_ID
		, Batch_ID
		, WO_NO
		, ERROR
FROM
(
	SELECT	DISTINCT 'SPIRO'					AS TEST
			, COALESCE(T.EXM_EMPLOYEE_ID , '')	AS Employee_ID
			, COALESCE(T.LAST_NAME		, '')	AS Last_Name
			, COALESCE(T.FIRST_NAME		, '')	AS First_Name
			, COALESCE(T.CO_EMPLOYEE_ID	, '')	AS Second_ID
			, COALESCE(T.BATCH_ID		, '')	AS Batch_ID
			, COALESCE(T.WO_NO			, '')	AS WO_NO
			, CASE	WHEN LEN(T.CO_EMPLOYEE_ID) > 8	THEN 'SECOND_ID EXCEEDS 8 DIGITS' 
					WHEN LEN(T.CO_EMPLOYEE_ID) = 0	THEN 'SECOND_ID MISSING'
					ELSE '' END					AS ERROR
	FROM [EXMCDF_DISNEY_Spirometry_V2] T
	WHERE PERS_ORG2_ID = '112096' 
		AND (COALESCE(T.CO_EMPLOYEE_ID, '') = '' OR LEN(T.CO_EMPLOYEE_ID) > 8)

	UNION ALL
	SELECT	DISTINCT 'RESPFIT'					AS TEST
			, COALESCE(T.EXM_EMPLOYEE_ID , '')	AS Employee_ID
			, COALESCE(T.LAST_NAME		, '')	AS Last_Name
			, COALESCE(T.FIRST_NAME		, '')	AS First_Name
			, COALESCE(T.CO_EMPLOYEE_ID	, '')	AS Second_ID
			, COALESCE(T.BATCH_ID		, '')	AS Batch_ID
			, COALESCE(T.WO_NO			, '')	AS WO_NO
			, CASE	WHEN LEN(T.CO_EMPLOYEE_ID) > 8	THEN 'SECOND_ID EXCEEDS 8 DIGITS' 
					WHEN LEN(T.CO_EMPLOYEE_ID) = 0	THEN 'SECOND_ID MISSING'
					ELSE '' END					AS ERROR
	FROM [dbo].[EXMCDF_DISNEY_RESPFIT_V2] T
	WHERE PERS_ORG2_ID = '112096' 
		AND (COALESCE(T.CO_EMPLOYEE_ID, '') = '' OR LEN(T.CO_EMPLOYEE_ID) > 8)

	UNION ALL
	SELECT	DISTINCT 'AUDIO'				AS TEST
			, COALESCE(T.EXM_EMPLOYEE_ID , '')	AS Employee_ID
			, COALESCE(T.LAST_NAME		, '')	AS Last_Name
			, COALESCE(T.FIRST_NAME		, '')	AS First_Name
			, COALESCE(T.CO_EMPLOYEE_ID	, '')	AS Second_ID
			, COALESCE(T.BATCH_ID		, '')	AS Batch_ID
			, COALESCE(T.WO_NO			, '')	AS WO_NO
			, CASE	WHEN LEN(T.CO_EMPLOYEE_ID) > 8	THEN 'SECOND_ID EXCEEDS 8 DIGITS' 
					WHEN LEN(T.CO_EMPLOYEE_ID) = 0	THEN 'SECOND_ID MISSING'
					ELSE '' END					AS ERROR
	FROM [dbo].[EXMCDF_DISNEY_AUDIO_V2] T 
	WHERE PERS_ORG2_ID = '112096' 
		AND (COALESCE(T.CO_EMPLOYEE_ID, '') = '' OR LEN(T.CO_EMPLOYEE_ID) > 8)
) X
ORDER BY Last_Name
		, First_Name


/*
							) t1	order by last_name, first_name					  
						  
						  FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX) ) +
				N'</table>'+
				N'<i>' + convert(varchar(128), serverproperty('servername')) + ':' + db_name() +'</i>' 
				;

				--set @tableHTML = replace(@tableHTML , '<td>', '<td style="vertical-align:top">')
				--select @tableHTML

				

				exec msdb.dbo.sp_sEND_dbmail 
				@profile_name = @EmailProfiLEName 
				, @recipients =  @EmailTO
				, @copy_recipients = @EmailCC
				, @blind_copy_recipients = @EmailBC
				, @FROM_address = @EmailFROM 
				, @subject = @EmailSubject
				, @body = @tableHTML
				, @body_format = 'HTML' 
				, @importance = @EmailImportance
				, @sensitivity = @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
				--,  @attach_query_result_as_file = 1
				--, @query_attachment_fiLEName = 'ErrorList.csv'  
*/
/*
------------------------------------
				exec msdb.dbo.sp_sEND_dbmail 
				@profile_name ='SQLAdmin' 
				, @recipients =  'chad.palmer@eXaminetics.com'
--				, @copy_recipients = 'chad.palmer@eXaminetics.com;DMS@examinetics.com'
				, @blind_copy_recipients = 'greg.godwin@examinetics.com'
				, @subject = 'Attention: Production Data Error DISNEY'
				, @body = @tableHTML
				, @body_format = 'HTML' 

				, @importance = 'HIGH'
				--,  @attach_query_result_as_file = 1
				--, @query_attachment_fiLEName = 'ErrorList.csv' 
------------------------------------
*/


	--END 

