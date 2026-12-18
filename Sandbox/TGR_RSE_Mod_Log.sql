-- =============================================
-- Author:		Randy Frain
-- Create date: 5/04/2017
-- Description:	Keep record data changes
-- =============================================
--CREATE TRIGGER dbo.TGR_RSE_Mod_Log
--   ON  dbo.[Examinetics$Resource Schedule Entry] 
--   AFTER UPDATE
--AS 
--BEGIN
	--SET NOCOUNT ON;
--INSERT INTO dbo.Examinetics$EXM_ChangeLog (tableNo, tableName, keyValue, fieldNo, fieldName, employeeNo, newValue, oldValue, changeDateTime, description, user_id, host_name, [system_user])
	SELECT	'50004'						AS TableNo
			, 'Resource Schedule Entry' AS TableName
			, INS.KeyValue				AS KEYVALUE
			, ''						AS FieldNo
			, INS.C_NAME				AS FieldName
			, ''						AS EmployeeNo
			, INS.C_VALUE				AS newValue
			, DEL.C_VALUE				AS oldValue
			, GETDATE()					AS ChangeDateTime 
			, 'RSE UPDATE TRIGGER'		AS Description 
			, ''						AS User_ID
			, HOST_NAME()				AS Host_Name
			, system_user				AS [system_user]
	FROM 
	(
		SELECT	'<key><wono>'
					+ CONVERT(VARCHAR(15), [Work Order No_] ) + '</wono>' 
					+ '</type>' + CONVERT(VARCHAR(15), [Type] ) + '</type>' 
					+ '<lnno>' + CONVERT(VARCHAR(15), [Line No_] ) + '</lnno></key>' AS KeyValue
				, C_NAME
				, C_VALUE
		FROM 
		(
			SELECT	[Work Order No_]
					, CONVERT(NVARCHAR(200), [Type]					)	COLLATE Latin1_General_100_CI_AS AS [Type]				
					, CONVERT(NVARCHAR(200), [Line No_]				)	COLLATE Latin1_General_100_CI_AS AS [Line No_]			
					, CONVERT(NVARCHAR(200), [Class]				)	COLLATE Latin1_General_100_CI_AS AS [Class]			
					, CONVERT(NVARCHAR(200), [No_]					)	COLLATE Latin1_General_100_CI_AS AS [No_]				
					, CONVERT(NVARCHAR(200), [Description]			)	COLLATE Latin1_General_100_CI_AS AS [Description]		
					, CONVERT(NVARCHAR(200), [Date], 121			)	COLLATE Latin1_General_100_CI_AS AS [Date]				
					, CONVERT(NVARCHAR(200), [Start Time], 121		)	COLLATE Latin1_General_100_CI_AS AS [Start Time]		
					, CONVERT(NVARCHAR(200), [Stop Time], 121		)	COLLATE Latin1_General_100_CI_AS AS [Stop Time]		
					, CONVERT(NVARCHAR(200), [Duration]				)	COLLATE Latin1_General_100_CI_AS AS [Duration]			
					, CONVERT(NVARCHAR(200), [Quantity]				)	COLLATE Latin1_General_100_CI_AS AS [Quantity]			
					, CONVERT(NVARCHAR(200), [Shift Code]			)	COLLATE Latin1_General_100_CI_AS AS [Shift Code]		
					, CONVERT(NVARCHAR(200), [Status]				)	COLLATE Latin1_General_100_CI_AS AS [Status]			
					, CONVERT(NVARCHAR(200), [Purpose]				)	COLLATE Latin1_General_100_CI_AS AS [Purpose]			
					, CONVERT(NVARCHAR(200), [start_actual], 121	)	COLLATE Latin1_General_100_CI_AS AS [start_actual]		
					, CONVERT(NVARCHAR(200), [stop_actual], 121		)	COLLATE Latin1_General_100_CI_AS AS [stop_actual]		
					, CONVERT(NVARCHAR(200), [break_time], 121		)	COLLATE Latin1_General_100_CI_AS AS [break_time]		
					, CONVERT(NVARCHAR(200), [link]					)	COLLATE Latin1_General_100_CI_AS AS [link]				
					, CONVERT(NVARCHAR(200), [screening_start], 121	)	COLLATE Latin1_General_100_CI_AS AS [screening_start]	
					, CONVERT(NVARCHAR(200), [screening_stop], 121	)	COLLATE Latin1_General_100_CI_AS AS [screening_stop]	
					, CONVERT(NVARCHAR(200), [break_notes]			)	COLLATE Latin1_General_100_CI_AS AS [break_notes]		
					, CONVERT(NVARCHAR(200), [mileage]				)	COLLATE Latin1_General_100_CI_AS AS [mileage]			
					, CONVERT(NVARCHAR(200), [resource_link]		)	COLLATE Latin1_General_100_CI_AS AS [resource_link]	
					, CONVERT(NVARCHAR(200), [appt_id]				)	COLLATE Latin1_General_100_CI_AS AS [appt_id]			
					, CONVERT(NVARCHAR(200), [send_to_dime]			)	COLLATE Latin1_General_100_CI_AS AS [send_to_dime]		
					, CONVERT(NVARCHAR(200), [truck_location]		)	COLLATE Latin1_General_100_CI_AS AS [truck_location]	
					, CONVERT(NVARCHAR(200), [truck_loc_other]		)	COLLATE Latin1_General_100_CI_AS AS [truck_loc_other]	
			FROM INSERTED 
		) I
			UNPIVOT
				(C_VALUE for C_NAME IN ([Class], [No_], [Description], [Date], [Start Time], [Stop Time], [Duration], [Quantity], [Shift Code], [Status]			
										, [Purpose], [start_actual], [stop_actual], [break_time], [link], [screening_start], [screening_stop], [break_notes], [mileage]
										, [resource_link], [appt_id], [send_to_dime], [truck_location], [truck_loc_other])) AS UNPVT
		) INS
			INNER JOIN
				(
					SELECT	'<key><wono>'
								+ CONVERT(VARCHAR(15), [Work Order No_] ) + '</wono>' 
								+ '</type>' + CONVERT(VARCHAR(15), [Type] ) + '</type>' 
								+ '<lnno>' + CONVERT(VARCHAR(15), [Line No_] ) + '</lnno></key>'  AS KeyValue
							, C_NAME
							, C_VALUE
					FROM 
					(
						SELECT	[Work Order No_]
								, CONVERT(NVARCHAR(200), [Type]					)	COLLATE Latin1_General_100_CI_AS AS [Type]				
								, CONVERT(NVARCHAR(200), [Line No_]				)	COLLATE Latin1_General_100_CI_AS AS [Line No_]			
								, CONVERT(NVARCHAR(200), [Class]				)	COLLATE Latin1_General_100_CI_AS AS [Class]			
								, CONVERT(NVARCHAR(200), [No_]					)	COLLATE Latin1_General_100_CI_AS AS [No_]				
								, CONVERT(NVARCHAR(200), [Description]			)	COLLATE Latin1_General_100_CI_AS AS [Description]		
								, CONVERT(NVARCHAR(200), [Date], 121			)	COLLATE Latin1_General_100_CI_AS AS [Date]				
								, CONVERT(NVARCHAR(200), [Start Time], 121		)	COLLATE Latin1_General_100_CI_AS AS [Start Time]		
								, CONVERT(NVARCHAR(200), [Stop Time], 121		)	COLLATE Latin1_General_100_CI_AS AS [Stop Time]		
								, CONVERT(NVARCHAR(200), [Duration]				)	COLLATE Latin1_General_100_CI_AS AS [Duration]			
								, CONVERT(NVARCHAR(200), [Quantity]				)	COLLATE Latin1_General_100_CI_AS AS [Quantity]			
								, CONVERT(NVARCHAR(200), [Shift Code]			)	COLLATE Latin1_General_100_CI_AS AS [Shift Code]		
								, CONVERT(NVARCHAR(200), [Status]				)	COLLATE Latin1_General_100_CI_AS AS [Status]			
								, CONVERT(NVARCHAR(200), [Purpose]				)	COLLATE Latin1_General_100_CI_AS AS [Purpose]			
								, CONVERT(NVARCHAR(200), [start_actual], 121	)	COLLATE Latin1_General_100_CI_AS AS [start_actual]		
								, CONVERT(NVARCHAR(200), [stop_actual], 121		)	COLLATE Latin1_General_100_CI_AS AS [stop_actual]		
								, CONVERT(NVARCHAR(200), [break_time], 121		)	COLLATE Latin1_General_100_CI_AS AS [break_time]		
								, CONVERT(NVARCHAR(200), [link]					)	COLLATE Latin1_General_100_CI_AS AS [link]				
								, CONVERT(NVARCHAR(200), [screening_start], 121	)	COLLATE Latin1_General_100_CI_AS AS [screening_start]	
								, CONVERT(NVARCHAR(200), [screening_stop], 121	)	COLLATE Latin1_General_100_CI_AS AS [screening_stop]	
								, CONVERT(NVARCHAR(200), [break_notes]			)	COLLATE Latin1_General_100_CI_AS AS [break_notes]		
								, CONVERT(NVARCHAR(200), [mileage]				)	COLLATE Latin1_General_100_CI_AS AS [mileage]			
								, CONVERT(NVARCHAR(200), [resource_link]		)	COLLATE Latin1_General_100_CI_AS AS [resource_link]	
								, CONVERT(NVARCHAR(200), [appt_id]				)	COLLATE Latin1_General_100_CI_AS AS [appt_id]			
								, CONVERT(NVARCHAR(200), [send_to_dime]			)	COLLATE Latin1_General_100_CI_AS AS [send_to_dime]		
								, CONVERT(NVARCHAR(200), [truck_location]		)	COLLATE Latin1_General_100_CI_AS AS [truck_location]	
								, CONVERT(NVARCHAR(200), [truck_loc_other]		)	COLLATE Latin1_General_100_CI_AS AS [truck_loc_other]	
						FROM DELETED 
					) D
						UNPIVOT
							(C_VALUE for C_NAME IN ([Class], [No_], [Description], [Date], [Start Time], [Stop Time], [Duration], [Quantity], [Shift Code], [Status]			
													, [Purpose], [start_actual], [stop_actual], [break_time], [link], [screening_start], [screening_stop], [break_notes], [mileage]
													, [resource_link], [appt_id], [send_to_dime], [truck_location], [truck_loc_other])) AS UNPVT
					) DEL ON DEL.KeyValue = INS.KeyValue
						AND DEL.C_NAME = INS.C_NAME
						AND COALESCE(DEL.C_VALUE, '') <> COALESCE(INS.C_VALUE , '')
--END

--GO
