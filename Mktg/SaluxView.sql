CREATE VIEW dbo.uv_NAV_Salux_FlowRates
AS
SELECT	Sort
		, PersonFlow
		, Protocol
		, Panel
		, FlowRate
		, FLOOR((PersonFlow * 1.0) * ((60 * 1.0) / FlowRate)) AS PersonFlowPerHour
		, FLOOR((PersonFlow * 1.0) * ((60 * 1.0) / FlowRate)) * 8 AS PersonFlowPer8Day
		, FLOOR((PersonFlow * 1.0) * ((60 * 1.0) / FlowRate)) * 9 AS PersonFlowPer9Day
		, FLOOR((PersonFlow * 1.0) * ((60 * 1.0) / FlowRate)) * 3 AS PersonFlowPer3Day
		, FLOOR((PersonFlow * 1.0) * ((60 * 1.0) / FlowRate)) * 4 AS PersonFlowPer4Day

FROM dbo.NAV_Salux_FlowRates 

GO