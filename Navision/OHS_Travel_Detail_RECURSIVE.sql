;WITH CTE
AS
(
       SELECT ROW_NUMBER() OVER (ORDER BY invoice_date, ticket) AS ROWNO
                     , PNR
                     , INVOICE_DATE
                     , TRAVEL_DATE
                     , TKT_TYPE
                     , TICKET
                     , ORIGINAL_TICKET
                     , GROSS_AMOUNT
                     , '+' AS PLUS
                     , PENALTY_AMOUNT
                              , convert(dec(16,2),PENALTY_AMOUNT) running_Penalty
                     , '-' AS MINUS
                     , CONVERT(DEC(16,2), 0) AS ORIGINAL_AMOUNT
                     , '=' AS EQUALS
                     , NET_AMOUNT
                     , CONVERT(VARCHAR(10), GROSS_AMOUNT) + ' + ' +  CONVERT(VARCHAR(10), PENALTY_AMOUNT) + ' - ' + CONVERT(VARCHAR(10), 0.00) + ' = ' + CONVERT(VARCHAR(10), NET_AMOUNT) AS RF
                              , convert(varchar(2000), Ticket) as Path
                              , 1 level
                              , convert(varchar(2000), TKT_TYPE) Transactions
       FROM [EXM_TravelMgmt].[dbo].[AIR_FILE]
       WHERE TKT_TYPE IN ('SALE', 'MCO')
                  or    (
                              TKT_TYPE not IN ('SALE', 'MCO') and 
                              ORIGINAL_TICKET not in (select ticket from AIR_FILE )
                        )

       UNION ALL
       SELECT C.ROWNO
                     , T.PNR
                     , T.INVOICE_DATE
                     , T.TRAVEL_DATE
                     , T.TKT_TYPE
                     , T.TICKET
                     , T.ORIGINAL_TICKET
                     , T.GROSS_AMOUNT
                     , C.PLUS
                     , T.PENALTY_AMOUNT
                              , convert(dec(16,2),C.running_Penalty + t.PENALTY_AMOUNT) running_Penalty
                     , C.MINUS
                     , C.GROSS_AMOUNT
                     , C.EQUALS
                     , T.NET_AMOUNT
                     , CONVERT(VARCHAR(10), T.GROSS_AMOUNT) + ' + ' +  CONVERT(VARCHAR(10), T.PENALTY_AMOUNT) + ' - ' + CONVERT(VARCHAR(10), C.GROSS_AMOUNT) + ' = ' + CONVERT(VARCHAR(10), T.NET_AMOUNT) AS RF
                              , convert(varchar(2000), c.Path + '>' + T.Ticket) as Path
                              , c.level + 1 level 
                               , convert(varchar(2000), c.transactions + ',' + t.TKT_TYPE) Transactions

       FROM CTE C
              INNER JOIN [EXM_TravelMgmt].[dbo].[AIR_FILE] T ON T.ORIGINAL_TICKET = C.TICKET
)

SELECT A.gross_amount + A.running_penalty EffectiveCost, A.*
FROM CTE A
       --INNER JOIN
       --       (
       --              SELECT ROWNO, count(*) hops
       --              FROM CTE
       --              GROUP BY ROWNO
       --       ) B ON B.ROWNO = A.ROWNO

where level = (select max(level) from cte c2 where c2.rowno = a.rowno)

--WHERE A.ROWNO IN
--(
--'1006'
--, '607'
--, '928'
--, '315'
--, '418'
--, '1355'
--, '214'
--, '1262'
--, '861'
--)
ORDER BY level desc, A.ROWNO , A.INVOICE_DATE

