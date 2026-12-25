#!/usr/bin/env bash
# Upload the sample files to the RAW_STAGE created in labs/03_setup_environment.sql.
# Needs the Snowflake CLI (section 3.2) with a working default connection.
#
#   ./scripts/upload_sample_data.sh            # files for labs 4.6 and 7.6
#   ./scripts/upload_sample_data.sh 2026_11_17 # the new file for lab 9.5
#   ./scripts/upload_sample_data.sh 2026_11_18 # the new file for lab 10.6
set -euo pipefail
cd "$(dirname "$0")/../data"
STAGE=@RETAIL_DB.BRONZE.RAW_STAGE

put() { snow sql -q "PUT file://$1 $STAGE/$2/ AUTO_COMPRESS=TRUE"; }

case "${1:-initial}" in
  initial)
    put orders_2026_11_16.csv orders
    put app_orders_2026_11_16.json app_orders ;;
  2026_11_17) put app_orders_2026_11_17.json app_orders ;;
  2026_11_18) put app_orders_2026_11_18.json app_orders ;;
  *) echo "unknown file set: $1" >&2; exit 1 ;;
esac
snow sql -q "LIST $STAGE"
