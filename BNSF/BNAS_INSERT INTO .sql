
--==============================================================================
-- 2	= DISTANCE
-- 4	= FIELDS
-- 8	= COLOR
-- 16	= HEARING
-- 32	= EXM
--==============================================================================


INSERT dbo.EXM_FRAExceptionsResolution
		(EMPLOYEE_ID, TEST_DATE, EXCEPTION_CODE, EXCEPTION, RESOLUTION_DATE, NOTES)
	VALUES	('1845065', '1/18/2016', 2, 'DISTANCE', '1/28/2016', 'Test for DISTANCE')
			, ('1849642', '2/08/2016', 2, 'DISTANCE', '2/18/2016', 'Test for DISTANCE')
			, ('1849645', '4/19/2016', 2, 'DISTANCE', '4/29/2016', 'Test for DISTANCE')
			, ('14584201', '3/08/2016', 2, 'DISTANCE', '3/18/2016', 'Test for DISTANCE')
			, ('14485776', '3/17/2016', 2, 'DISTANCE', '3/27/2016', 'Test for DISTANCE')
			, ('1843450', '2/23/2016', 2, 'DISTANCE', '3/04/2016', 'Test for DISTANCE')
			, ('1759138', '3/28/2016', 2, 'DISTANCE', '4/07/2016', 'Test for DISTANCE, EXM')
			, ('1754655', '2/10/2016', 2, 'DISTANCE', '2/20/2016', 'Test for DISTANCE, FIELDS, COLOR')
			, ('14469496', '3/22/2016', 2, 'DISTANCE', '4/01/2016', 'Test for DISTANCE, FIELDS')
			, ('1743879', '4/06/2016', 4, 'FIELDS', '4/16/2016', 'Test for DISTANCE, FIELDS')
			, ('1814642', '2/24/2016', 8, 'COLOR', '3/05/2016', 'Test for DISTANCE, FIELDS, COLOR')
			, ('1843868', '3/07/2016', 4, 'FIELDS', '3/17/2016', 'Test for FIELDS')
			, ('14502168', '4/07/2016', 4, 'FIELDS', '4/17/2016', 'Test for FIELDS')
			, ('1747774', '2/23/2016', 4, 'FIELDS', '3/04/2016', 'Test for FIELDS')
			, ('1743897', '4/20/2016', 16, 'HEARING', '4/30/2016', 'Test for HEARING')
			, ('1798414', '1/12/2016', 16, 'HEARING', '1/22/2016', 'Test for HEARING')
			, ('1731762', '3/08/2016', 16, 'HEARING', '3/18/2016', 'Test for HEARING')
			, ('1754655', '2/10/2016', 8, 'COLOR', '2/20/2016', 'Test for DISTANCE, FIELDS, COLOR')

SELECT *
FROM dbo.EXM_FRAExceptionsResolution
