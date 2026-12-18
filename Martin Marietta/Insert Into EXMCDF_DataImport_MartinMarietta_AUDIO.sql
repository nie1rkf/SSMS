select max(log_id) from dbo.EXMCDF_DataImport_MartinMarietta_AUDIO

insert into dbo.EXMCDF_DataImport_MartinMarietta_AUDIO (
[LOG_ID]
, [LoadedDate]
, [WO_No]
, [ORG2_ID]
, [ORG9_ID]
, [EMPLOYEE_ID]
, [SECOND_ID]
, [LAST_NAME]
, [FIRST_NAME]
, [GENDER]
, [BIRTH_DATE]
, [TEST_DATE]
, [TEST_TIME]
, [TEST_TYPE]
, [LEFT_500HZ]
, [LEFT_1KHZ]
, [LEFT_2KHZ]
, [LEFT_3KHZ]
, [LEFT_4KHZ]
, [LEFT_6KHZ]
, [LEFT_8KHZ]
, [RIGHT_500HZ]
, [RIGHT_1KHZ]
, [RIGHT_2KHZ]
, [RIGHT_3KHZ]
, [RIGHT_4KHZ]
, [RIGHT_6KHZ]
, [RIGHT_8KHZ]
, [Audiometer_Model]
, [Audiometer_SN]
, [Calibration_Date]
, [Tester])

values (57, '12/27/2022', '636619', '100813', '291158', '19069585', '972903', 'CRAIG', 'KINLEY', 'M', '06/30/1994', '07/07/2022', '07:50', 'A', 10, 10, 10, 20, 5, 15, 10, 15, 5, 10, 10, 5, 20, 20, 'CCA-200m', '66239', '07/11/2021', 'D. Paydock')

exec dbo.up_EXMCDF_MartinMarietta_AUDIO_Vendor_Feed 57
