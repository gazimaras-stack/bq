-- IP ALANI KESFI
-- fct_events'te IP adresi tutan kolon veya event parametresi var mi?
-- Multi-statement: tek seferde calistirin, iki sonuc tablosu uretir.

-- 1) Adinda "ip" gecen kolonlar
SELECT field_path, data_type
FROM `pr-n11-productanalytics.analytics_166944308.INFORMATION_SCHEMA.COLUMN_FIELD_PATHS`
WHERE table_name = 'fct_events'
  AND REGEXP_CONTAINS(LOWER(field_path), r'(^|[._])ip|ip($|[._])|address|remote|client');

-- 2) InternalAB eventlerinde IP'ye benzeyen parametreler (son 3 gun)
--    Anahtar adinda "ip" gecenler ve degeri IPv4 / IPv6 bicimindeki tum anahtarlar
SELECT
  ep.key,
  COUNT(*)                                             AS event,
  COUNTIF(REGEXP_CONTAINS(ep.value.string_value,
          r'^\d{1,3}(\.\d{1,3}){3}$|^[0-9a-fA-F:]{6,}$'))   AS ip_bicimli_deger,
  ARRAY_AGG(DISTINCT ep.value.string_value IGNORE NULLS LIMIT 3) AS ornek_degerler
FROM `pr-n11-productanalytics.analytics_166944308.fct_events` f,
     UNNEST(f.event_params) ep
WHERE f.event_date BETWEEN DATE_SUB(CURRENT_DATE('Europe/Istanbul'), INTERVAL 3 DAY)
                       AND DATE_SUB(CURRENT_DATE('Europe/Istanbul'), INTERVAL 1 DAY)
  AND f.platform = 'WEB'
  AND f.event_name = 'InternalAB'
GROUP BY 1
HAVING REGEXP_CONTAINS(LOWER(ep.key), r'ip|addr|remote|client')
    OR COUNTIF(REGEXP_CONTAINS(ep.value.string_value,
               r'^\d{1,3}(\.\d{1,3}){3}$|^[0-9a-fA-F:]{6,}$')) > 0
ORDER BY event DESC;
