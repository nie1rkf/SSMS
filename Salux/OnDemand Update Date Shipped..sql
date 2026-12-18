SELECT CONVERT(DATE, UPS.PickupDate) AS Date_Shipped, *
FROM EXM_NAVISION.dbo.uv_OnDemandWorkOrderShipping WOS
	LEFT OUTER JOIN dbo.EXM_UPS_QuantumView_Manifest UPS ON UPS.PkgReferenceValue = WOS.WorkOrderNo COLLATE Latin1_General_100_CI_AS
													AND UPS.ShipperNumber = '0E80Y8'
													AND COALESCE(UPS.PkgDescription, '') <> 'Return'
WHERE WOS.[Company No_] <> '100000'
	AND UPS.TrackingNumber IS NOT NULL
	AND WOS.Date_Shipped IS NULL


