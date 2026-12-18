select h.* -- distinct h.INSTRUMENT_ID, h.t0
from dbo.hearing h
	inner join dbo.BATCH b on b.BATCH_ID = h.BATCH_ID
						and b.Historical = 0
						and b.Source_Type = 'client'
where year(TEST_DATE) = 2019
and ORG2_ID = '102427' --'102293'
and t0 is null