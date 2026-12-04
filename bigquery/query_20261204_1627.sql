SUM(sm.f_gmv) as total_gmv,   
        COUNT(DISTINCT sm.buyer_id) AS buyer_count,
        COUNT(DISTINCT sm.seller_id) AS seller_count,
        SUM(sm.QUANTITY) AS item_quantity,
        SUM(sm.F_NET_REVENUE_EXCL_VAT_V1) AS net_revenue        
      FROM pr-n11-productanalytics.oracle_tables.edw_order_item_sales_metrics AS sm
      WHERE sm.ORDER_STATUS IN ('COMPLETED', 'IN_PROGRESS')
            AND sm.ORDER_ITEM_STATUS NOT IN ('CANCELED', 'INVALID', 'REJECTED', 'RETURNED', 'WAIT_TRANSACTION', 'FRAUD', 'CHARGEBACK')
            AND sm.ORDER_ITEM_TYPE IN ('Gsm', 'PrepaidCargo', 'Product', 'Travel', 'Private')
            AND DATE(SM.PURCHASE_DATE_DT) BETWEEN DATE_TRUNC(DATE_SUB(CURRENT_DATE("Europe/Istanbul"), INTERVAL 365 DAY), MONTH) AND DATE_SUB(CURRENT_DATE("Europe/Istanbul"), INTERVAL 1 DAY)
      GROUP BY ALL 
    ),

    backend_summary AS (
      SELECT 
        dt.*,
        "Daily" AS table_time
      FROM daily_backend_table AS dt

      UNION ALL 

      SELECT
        wt.*,
        "Weekly" AS table_time
      FROM weekly_backend_table AS wt

      UNION ALL 

      SELECT
        mt.*,
        "Montly" AS table_time  
      FROM monthly_backend_table AS mt
