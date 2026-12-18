select * from dbo.BATCH where WO_No = '602580'

DECLARE @BatchCurrentNumberOUT VARCHAR(20)
EXEC dbo.up_EXM_GetSerialNumber 'BATCH', 1, @BatchCurrentNumberOUT OUTPUT
SELECT @BatchCurrentNumberOUT

INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop, Historical)
VALUES ('4796168', SYSTEM_USER, GETDATE(), '3rd Party', '602580', 'CLIENT', 'client submitted', '112936', '2021-08-19 00:00:00.000', '2021-11-04 00:00:00.000', 0)

