-- select * from  dbo.EXMCDF_Control order by id
--========================================================
-- dbo.EXMCDF_Destination
--========================================================
DECLARE @Destination_IDENTITY INT
DECLARE @Destination VARCHAR(128)
SET @Destination = '\\mercator\CDF\OutGoing\Corteva'

INSERT INTO dbo.EXMCDF_Destination (Path)
	VALUES (@Destination)

SET @Destination_IDENTITY = SCOPE_IDENTITY() 

PRINT 'dbo.EXMCDF_Destination'
SELECT * FROM dbo.EXMCDF_Destination WHERE ID = @Destination_IDENTITY

--========================================================
-- dbo.EXMCDF_Format
--========================================================
DECLARE @Format_IDENTITY	INT
DECLARE @Format_Name		VARCHAR(50)
DECLARE @Format_Description	VARCHAR(250)
DECLARE @Format				VARCHAR(MAX)
DECLARE @Format_Query		VARCHAR(MAX)

SET @Format_Name		= 'CSV'
SET @Format_Description	= 'CSV file'
SET @Format				= 'CSV file'
SET @Format_Query		= 'EXECUTE dbo.EXMCDF_CONTROL_45'

INSERT INTO dbo.EXMCDF_Format (Name, Description, [Format], Query)
	VALUES (@Format_Name, @Format_Description, @Format, @Format_Query)

SET @Format_IDENTITY = SCOPE_IDENTITY() 

PRINT 'dbo.EXMCDF_Format'
SELECT * FROM dbo.EXMCDF_Format WHERE ID = @Format_IDENTITY

--========================================================
-- dbo.EXMCDF_Control
--========================================================
DECLARE @Control_IDENTITY				INT
DECLARE @Control_ORG2_ID				VARCHAR(12)
DECLARE @Control_Name					VARCHAR(50)
DECLARE @Control_Description			VARCHAR(250)
DECLARE @Control_ScheduleDescription	VARCHAR(MAX)
DECLARE	@Start_Date						DATETIME
DECLARE	@End_Date						DATETIME
DECLARE @Send_Delay						DATETIME

SET @Control_ORG2_ID				= '351229'
SET @Control_Name					= 'Corteva'				
SET @Control_Description			= 'Corteva Test Report Exports'
SET @Control_ScheduleDescription	= 'Weekly at 2:00 AM'
SET @Start_Date						= DATEADD(DAY, -1, GETDATE())
SET @End_Date						= '9999-12-31 00:00:00.000' --DATEADD(DAY, -1, GETDATE())
SET @Send_Delay						= '1900-01-02 00:00:00.000'

INSERT INTO dbo.EXMCDF_Control (Client_Org2, Name, Description, Schedule_Description, Destination_ID, Format_ID, Start_Date, End_Date, Send_Delay)
	SELECT	@Control_ORG2_ID, @Control_Name, @Control_Description, @Control_ScheduleDescription, @Destination_IDENTITY, @Format_IDENTITY, @Start_Date, @End_Date, @Send_Delay

SET @Control_IDENTITY = SCOPE_IDENTITY() 

PRINT 'dbo.EXMCDF_Control'
SELECT	* FROM dbo.EXMCDF_Control WHERE ID = @Control_IDENTITY

--========================================================
-- dbo.EXMCDF_Control_Facility
--========================================================
INSERT INTO dbo.EXMCDF_Control_Facility (Control_ID, ORG9_id)
	VALUES (@Control_IDENTITY, 'ALL')

PRINT 'dbo.EXMCDF_Control_Facility'
SELECT * FROM dbo.EXMCDF_Control_Facility WHERE Control_ID = @Control_IDENTITY

--========================================================
-- dbo.EXMCDF_Control_Record_Type
--========================================================
DECLARE @Record_Type_ID	INT
SET @Record_Type_ID	= 47	-- HEARING
--SET @Record_Type_ID	= 95	-- RESPFIT
--SET @Record_Type_ID = 177	-- Clearance
--SET @Record_Type_ID = 54	-- ILOX


INSERT INTO dbo.EXMCDF_Control_Record_Type (Control_ID, Record_Type_ID)
	VALUES (@Control_IDENTITY, @Record_Type_ID)
/*
SET @Record_Type_ID	= 95	-- RESPFIT
INSERT INTO dbo.EXMCDF_Control_Record_Type (Control_ID, Record_Type_ID)
	VALUES (@Control_IDENTITY, @Record_Type_ID)

SET @Record_Type_ID	= 177	-- Clearance
INSERT INTO dbo.EXMCDF_Control_Record_Type (Control_ID, Record_Type_ID)
	VALUES (@Control_IDENTITY, @Record_Type_ID)

SET @Record_Type_ID	= 104	-- PFT
INSERT INTO dbo.EXMCDF_Control_Record_Type (Control_ID, Record_Type_ID)
	VALUES (@Control_IDENTITY, @Record_Type_ID)

SET @Record_Type_ID	= 118	-- Vision
INSERT INTO dbo.EXMCDF_Control_Record_Type (Control_ID, Record_Type_ID)
	VALUES (@Control_IDENTITY, @Record_Type_ID)
*/
PRINT 'dbo.EXMCDF_Control_Record_Type'
SELECT * FROM dbo.EXMCDF_Control_Record_Type WHERE Control_ID = @Control_IDENTITY

