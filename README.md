SAP to BigQuery Data Quality Monitoring — Ford Motor Company
Overview

This project provides a daily data quality monitoring framework for reconciling SAP source record counts with BigQuery raw/staging loads.
It ensures data completeness and integrity across multiple critical finance and master data tables such as ACDOCA, BSEG, BKPF, ANLA, MARA, and others.

The core logic compares pipeline audit counts with record counts in raw tables and flags mismatches to support fast triage and root-cause analysis.

Architecture
SAP S/4HANA → CDS Views → GCS Landing → BigQuery Raw Layer
        ↓                              ↓
    Pipeline Audit Logs       Record Count Aggregation
        ↓                              ↓
               BigQuery Reconciliation Query
                        ↓
                MATCH / MISMATCH

Key Features

Reconciles audit table counts vs. raw table counts per table_name and as_of_date.

Supports special matching logic for ACDOCA (handles late-arriving data / CDC).

Captures total_success_records, total_failed_records, daily_raw_table_count, and differences.

Groups tables into two parsing paths depending on how the date token is encoded in file names.

Flags rows as MATCH or MISMATCH for daily review.

Enables integration with Looker dashboards or alerts (email/Slack).

Tables Monitored
Category	Tables
Finance / Journal	ACDOCA, BSEG, BKPF, EKRS, RBKP, RBKPBL, TRKWA, RSEG, VBRK, VBRP
Master Data / Others	ANLA, ANLB, CEPC, COAS, CSKS, FTDOC, FTYDDA, KNA1, KNB1, LFA1, LFB1, MARA, MBEW, RBTX, RBVS, RBWT, SKA1

How the SQL Works

Parse Date & Table Name

Extracts as_of_date and table_name from df_gcs_file_name.

Derives table name from CDS view structure.

Filters to the last 90 days.

Join to Audit Data

Pulls from ierpf_audit_info table containing pipeline job metadata and success/failure counts.

Aggregate Raw Counts

Counts daily records per table from the staging/raw datasets.

Reconcile Counts

Compares raw vs. audit vs. GDIA counts.

Flags MATCH if numbers align, with special logic for ACDOCA.

Produce Final DQ Output

Columns include as_of_date, table_name, job_name, counts, and count_check.
