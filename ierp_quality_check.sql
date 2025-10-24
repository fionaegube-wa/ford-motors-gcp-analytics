SELECT
  DATE,
  table_name,
  job_name,
  cds_view_name,
  job_run_status,
  from_last_changed_datetime,
  to_last_changed_datetime,
  total_success_records,
  total_failed_records,
  daily_raw_table_count,
  daily_count_diff,
  gdia_record_count AS timestamp_table_count,
  CASE
    WHEN table_name = 'ACDOCA' AND ((CAST(TOTAL_SUCCESS_RECORDS AS INT) = daily_raw_table_count) OR CAST(TOTAL_SUCCESS_RECORDS AS INT) = gdia_record_count) THEN 'MATCH'
    WHEN daily_raw_table_count = CAST(TOTAL_SUCCESS_RECORDS AS INT) THEN 'MATCH'
    ELSE 'MISMATCH'
END
  AS count_check
FROM (
  SELECT
    *,
    COALESCE(TOTAL_RECORDS,0) AS daily_raw_table_count,
    COALESCE(TOTAL_RECORDS - (CAST(TOTAL_SUCCESS_RECORDS AS INT)),0) AS daily_count_diff
  FROM (
    SELECT
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(8)],0,8) AS DATE,
      E.*,
      (
      SELECT
        v
      FROM
        UNNEST(SPLIT(CDS_VIEW_NAME, '_')) v
      WITH
      OFFSET
        o
      WHERE
        v != ''
      ORDER BY
        o DESC
      LIMIT
        1) table_name,
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_audit_raw.ierpf_audit_info E
    WHERE
      CAST(FORMAT_DATE('%Y-%m-%d', PARSE_DATE('%Y%m%d', SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(8)],0,8)))AS DATE) >= DATE_ADD(CURRENT_DATE(), INTERVAL -90 DAY))E
  LEFT JOIN (
    SELECT
      'ACDOCA' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(4)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_stg.acdoca_stg
    WHERE
      CAST(FORMAT_DATE('%Y-%m-%d', PARSE_DATE('%Y%m%d', SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(4)],0,8)))AS DATE) >= DATE_ADD(CURRENT_DATE(), INTERVAL -90 DAY)
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(4)],0,8)
    UNION ALL
    SELECT
      'BSEG' AS table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_stg.bseg_stg
    WHERE
      CAST(FORMAT_DATE('%Y-%m-%d', PARSE_DATE('%Y%m%d', SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) ))AS DATE) >= DATE_ADD(CURRENT_DATE(), INTERVAL -90 DAY)
    GROUP BY
      table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(2)],0,8)
    UNION ALL
    SELECT
      'BKPF' AS table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) AS DATE,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_stg.bk_pf_stg
    WHERE
      CAST(FORMAT_DATE('%Y-%m-%d', PARSE_DATE('%Y%m%d', SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) ))AS DATE) >= DATE_ADD(CURRENT_DATE(), INTERVAL -90 DAY)
    GROUP BY
      table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(2)],0,8)
    UNION ALL
    SELECT
      'EKRS' AS table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) AS DATE,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_proprietary_raw.ekrs
    WHERE
      CAST(FORMAT_DATE('%Y-%m-%d', PARSE_DATE('%Y%m%d', SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) ))AS DATE) >= DATE_ADD(CURRENT_DATE(), INTERVAL -90 DAY)
    GROUP BY
      table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(2)],0,8)
    UNION ALL
    SELECT
      'RBKP' AS table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) AS DATE,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_secret_raw.rb_kp
    WHERE
      CAST(FORMAT_DATE('%Y-%m-%d', PARSE_DATE('%Y%m%d', SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) ))AS DATE) >= DATE_ADD(CURRENT_DATE(), INTERVAL -90 DAY)
    GROUP BY
      table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(2)],0,8)
    UNION ALL
    SELECT
      'RBKPBL' AS table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(4)],0,8) AS DATE,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_proprietary_raw.rb_kp_blocked
    WHERE
      CAST(FORMAT_DATE('%Y-%m-%d', PARSE_DATE('%Y%m%d', SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(4)],0,8)))AS DATE) >= DATE_ADD(CURRENT_DATE(), INTERVAL -90 DAY)
    GROUP BY
      table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(4)],0,8)
    UNION ALL
    SELECT
      'TRKWA' AS table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) AS DATE,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_proprietary_raw.rkwa
    WHERE
      CAST(FORMAT_DATE('%Y-%m-%d', PARSE_DATE('%Y%m%d', SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) ))AS DATE) >= DATE_ADD(CURRENT_DATE(), INTERVAL -90 DAY)
    GROUP BY
      table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(2)],0,8)
    UNION ALL
    SELECT
      'RSEG' AS table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) AS DATE,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_secret_raw.rseg
    WHERE
      CAST(FORMAT_DATE('%Y-%m-%d', PARSE_DATE('%Y%m%d', SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) ))AS DATE) >= DATE_ADD(CURRENT_DATE(), INTERVAL -90 DAY)
    GROUP BY
      table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(2)],0,8)
    UNION ALL
    SELECT
      'VBRK' AS table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) AS DATE,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_proprietary_raw.vbrk
    WHERE
      CAST(FORMAT_DATE('%Y-%m-%d', PARSE_DATE('%Y%m%d', SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) ))AS DATE) >= DATE_ADD(CURRENT_DATE(), INTERVAL -90 DAY)
    GROUP BY
      table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(2)],0,8)
    UNION ALL
    SELECT
      'VBRP' AS table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) AS DATE,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_proprietary_raw.vbrp
    WHERE
      CAST(FORMAT_DATE('%Y-%m-%d', PARSE_DATE('%Y%m%d', SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(2)],0,8) ))AS DATE) >= DATE_ADD(CURRENT_DATE(), INTERVAL -90 DAY)
    GROUP BY
      table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(2)],0,8) ) A
  ON
    E.table_name = A.source_table_name
    AND E.date = A.source_date)
WHERE
  table_name IN ('ACDOCA',
    'BKPF',
    'BSEG',
    'EKRS',
    'RBKP',
    'RBKPBL',
    'TRKWA',
    'RSEG',
    'VBRK',
    'VBRP' )
UNION ALL
SELECT
  DATE,
  table_name,
  job_name,
  cds_view_name,
  job_run_status,
  from_last_changed_datetime,
  to_last_changed_datetime,
  total_success_records,
  total_failed_records,
  daily_raw_table_count,
  daily_count_diff,
  gdia_record_count AS timestamp_table_count,
  CASE
    WHEN daily_raw_table_count = CAST(TOTAL_SUCCESS_RECORDS AS INT) THEN 'MATCH'
    ELSE 'MISMATCH'
END
  AS count_check
FROM (
  SELECT
    *,
    COALESCE(TOTAL_RECORDS,0) AS daily_raw_table_count,
    COALESCE(TOTAL_RECORDS - (CAST(TOTAL_SUCCESS_RECORDS AS INT)),0) AS daily_count_diff
  FROM (
    SELECT
      'ANLA' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(3)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_confidential_lc_vw.anla_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(3)],0,8)
    UNION ALL
    SELECT
      'ANLB' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(3)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_proprietary_lc_vw.anlb_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(3)],0,8)
    UNION ALL
    SELECT
      'CEPC' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(3)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_proprietary_lc_vw.cepc_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(3)],0,8)
    UNION ALL
    SELECT
      'COAS' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(3)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_proprietary_lc_vw.coas_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(3)],0,8)
    UNION ALL
    SELECT
      'CSKS' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(3)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_proprietary_lc_vw.csks_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(3)],0,8)
    UNION ALL
    SELECT
      'FTDOC' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(5)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_proprietary_lc_vw.faat_doc_it_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(5)],0,8)
    UNION ALL
    SELECT
      'FTYDDA' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(7)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_proprietary_lc_vw.faat_ydda_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(7)],0,8)
    UNION ALL
    SELECT
      'KNA1' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(3)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_confidential_lc_vw.kna1_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(3)],0,8)
    UNION ALL
    SELECT
      'KNB1' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(3)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_confidential_lc_vw.knb1_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(3)],0,8)
    UNION ALL
    SELECT
      'LFA1' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(3)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_secret_lc_vw.lfa1_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(3)],0,8)
    UNION ALL
    SELECT
      'LFB1' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(3)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_secret_lc_vw.lfb1_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(3)],0,8)
    UNION ALL
    SELECT
      'MARA' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(3)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_secret_lc_vw.mara_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(3)],0,8)
    UNION ALL
    SELECT
      'MBEW' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(5)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_secret_lc_vw.mbew_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(5)],0,8)
    UNION ALL
    SELECT
      'RBTX' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(5)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_confidential_lc_vw.rbtx_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(5)],0,8)
    UNION ALL
    SELECT
      'RBVS' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(5)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_confidential_lc_vw.rbvs_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(5)],0,8)
    UNION ALL
    SELECT
      'RBWT' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(5)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_confidential_lc_vw.rbwt_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(5)],0,8)
    UNION ALL
    SELECT
      'SKA1' AS source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(3)],0,8) AS source_date,
      COUNT(*) AS TOTAL_RECORDS
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_confidential_lc_vw.ska1_vw
    GROUP BY
      source_table_name,
      SUBSTRING(SPLIT(df_gcs_file_name,'_') [SAFE_OFFSET(3)],0,8)) A
  LEFT JOIN (
    SELECT
      SUBSTRING(SPLIT(df_gcs_file_name,'_')[SAFE_OFFSET(8)],0,8) AS DATE,
      E.*,
      (
      SELECT
        v
      FROM
        UNNEST(SPLIT(CDS_VIEW_NAME, '_')) v
      WITH
      OFFSET
        o
      WHERE
        v != ''
      ORDER BY
        o DESC
      LIMIT
        1) table_name,
    FROM
      prj-dfdl-407-ierpf-p-407.bq_407_ierpf_audit_raw.ierpf_audit_info E )E
  ON
    E.table_name = A.source_table_name
    AND E.date = A.source_date
  WHERE
    table_name IN ( 'ANLA',
      'ANLB',
      'CEPC',
      'COAS',
      'CSKS',
      'FTDOC',
      'FTYDDA',
      'KNA1',
      'KNB1',
      'LFA1',
      'LFB1',
      'MARA',
      'MBEW',
      'RBTX',
      'RBVS',
      'RBWT',
      'SKA1') )
ORDER BY
  DATE DESC,
  table_name
