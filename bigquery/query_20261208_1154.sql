WITH uniq_seller_oracle AS (
    SELECT 
      CAST(sl.seller_id AS STRING) AS seller_id,
      sl.nickname
    FROM pr-n11-productanalytics.oracle_tables.edw_seller AS sl
),
success_calculation_data_ga4 AS (
  SELECT
    DISTINCT DATE(TIMESTAMP_MICROS(ev.event_timestamp), "Europe/Istanbul") AS session_date,
    ev.user_id,
    us.nickname,
    "Success Calculation" AS action_type, 
    ev.platform as platform
  FROM `n11-data-lake.analytics_432744201.events_*` ev   
  LEFT JOIN uniq_seller_oracle AS us ON ev.user_id = us.seller_id 
  WHERE _TABLE_SUFFIX >= "20260213" and _TABLE_SUFFIX < FORMAT_DATE("%Y%m%d",CURRENT_DATE("Europe/Istanbul")) AND ev.event_name IN ("calculate_success")
  union all
  select
    DISTINCT DATE(TIMESTAMP_MICROS(ev.event_timestamp), "Europe/Istanbul") AS session_date,
    ev.user_id,
    us.nickname,
    "Success Calculation" AS action_type, 
    ev.platform as platform
  FROM `pr-n11-productanalytics.analytics_510153608.events_*` ev
  LEFT JOIN uniq_seller_oracle AS us ON ev.user_id = us.seller_id 
  where _TABLE_SUFFIX >= '20260705' and _TABLE_SUFFIX < FORMAT_DATE("%Y%m%d",CURRENT_DATE("Europe/Istanbul")) AND event_name IN ("calculate_success")),

--------
