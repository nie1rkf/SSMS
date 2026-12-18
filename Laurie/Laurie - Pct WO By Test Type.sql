select	count(WO_No)			as wo_no
		, sum(Blood_Samples)	as Blood_Samples
		, sum(Clinic_Visit )	as Clinic_Visit
		, sum(ECG		   )	as ECG
		, sum(Hearing	   )	as Hearing
		, sum(ILOX		   )	as ILOX
		, sum(Questionnaire)	as Questionnaire
		, sum(RespFit	   )	as RespFit
		, sum(Spirometry   )	as Spirometry
		, sum(Urine_Sample )	as Urine_Sample
		, sum(Vision	   )	as Vision
		, sum(XRay		   )	as XRay
		, sum(Resp_Clearance)	as Resp_Clearance	
		, sum(Other_Clearance)	as Other_Clearance
from
(
	select	WO_No
			, case when sum(Blood_Samples)	 > 1 then 1 else 0 end	as Blood_Samples
			, case when sum(Clinic_Visit)	 > 1 then 1 else 0 end	as Clinic_Visit
			, case when sum(ECG)			 > 1 then 1 else 0 end	as ECG
			, case when sum(Hearing)		 > 1 then 1 else 0 end	as Hearing
			, case when sum(ILOX)			 > 1 then 1 else 0 end	as ILOX
			, case when sum(Questionnaire)	 > 1 then 1 else 0 end	as Questionnaire
			, case when sum(RespFit)		 > 1 then 1 else 0 end	as RespFit
			, case when sum(Spirometry)		 > 1 then 1 else 0 end	as Spirometry
			, case when sum(Urine_Sample)	 > 1 then 1 else 0 end	as Urine_Sample
			, case when sum(Vision)			 > 1 then 1 else 0 end	as Vision
			, case when sum(XRay)			 > 1 then 1 else 0 end	as XRay
			, case when sum(Resp_Clearance)	 > 1 then 1 else 0 end	as Resp_Clearance	
			, case when sum(Other_Clearance) > 1 then 1 else 0 end	as Other_Clearance
	from
	(
		select	WO_No
				, BATCH_ID
				, COALESCE(Blood_Sample_Tests_Keyed, 0)		+ COALESCE(Blood_Sample_Tests_Imported, 0)	AS Blood_Samples
				, COALESCE(Clinic_Visit_Tests_Keyed, 0)		+ COALESCE(Clinic_Visit_Tests_Imported, 0)	AS Clinic_Visit
				, COALESCE(ECG_Tests_Keyed, 0)				+ COALESCE(ECG_Tests_Imported, 0)			AS ECG
				, COALESCE(Hearing_Tests_Keyed, 0)			+ COALESCE(Hearing_Tests_Imported, 0)		AS Hearing
				, COALESCE(ILOX_Tests_Keyed, 0)				+ COALESCE(ILOX_Tests_Imported, 0)			AS ILOX
				, COALESCE(Questionnaire_Tests_Keyed, 0)	+ COALESCE(Questionnaire_Tests_Imported, 0)	AS Questionnaire
				, COALESCE(RespFit_Tests_Keyed, 0)			+ COALESCE(RespFit_Tests_Imported, 0)		AS RespFit
				, COALESCE(Spirometry_Tests_Keyed, 0)		+ COALESCE(Spirometry_Tests_Imported, 0)	AS Spirometry
				, COALESCE(Urine_Sample_Tests_Keyed, 0)		+ COALESCE(Urine_Sample_Tests_Imported, 0)	AS Urine_Sample
				, COALESCE(Vision_Tests_Keyed, 0)			+ COALESCE(Vision_Tests_Imported, 0)		AS Vision
				, COALESCE(XRay_Tests_Keyed, 0)				+ COALESCE(XRay_Tests_Imported, 0)			AS XRay
				, COALESCE(Resp_Clearance_Tests_Keyed, 0)	+ COALESCE(Resp_Clearance_Tests_Imported, 0) AS Resp_Clearance
				, COALESCE(Other_Clearance_Tests_Keyed, 0)	+ COALESCE(Other_Clearance_Tests_Imported, 0) AS Other_Clearance
		from dbo.batch
		where start >='1/1/2015' and stop <= getdate()
	) t
	group by WO_No
) a
