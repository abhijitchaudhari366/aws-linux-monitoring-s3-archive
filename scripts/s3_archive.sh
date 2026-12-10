#!/bin/bash

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="$BASE_DIR/config/aws.env"
LOG_FILE="$BASE_DIR/s3_archive.log"

export PATH="/usr/bin:/bin"

exec >> "$LOG_FILE" 2>&1

echo "=========================================="
echo "S3 archival started: $(date)"
echo "=========================================="

if [ ! -f "$CONFIG_FILE" ]; then
    echo "ERROR: Configuration file not found."
    exit 1
fi

source "$CONFIG_FILE"

if [ -z "$S3_BUCKET" ] || [ -z "$AWS_REGION" ]; then
    echo "ERROR: S3_BUCKET or AWS_REGION is missing."
    exit 1
fi

if ! command -v aws >/dev/null 2>&1; then
    echo "ERROR: AWS CLI not installed."
    exit 1
fi

aws s3 sync "$BASE_DIR/reports/" "$S3_BUCKET/reports/" --region "$AWS_REGION"
REPORT_STATUS=$?

aws s3 sync "$BASE_DIR/logs/" "$S3_BUCKET/logs/" --region "$AWS_REGION"
LOG_STATUS=$?

if [ "$REPORT_STATUS" -eq 0 ] && [ "$LOG_STATUS" -eq 0 ]; then
    echo "SUCCESS: Reports and logs synchronized to S3."
    FINAL_STATUS=0
else
    echo "ERROR: Reports status=$REPORT_STATUS, Logs status=$LOG_STATUS"
    FINAL_STATUS=1
fi

echo "S3 archival completed: $(date)"
echo
exit "$FINAL_STATUS"
