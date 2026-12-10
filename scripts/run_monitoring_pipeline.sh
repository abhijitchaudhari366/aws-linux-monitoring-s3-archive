#!/bin/bash

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PIPELINE_LOG="$BASE_DIR/monitoring_pipeline.log"

exec >> "$PIPELINE_LOG" 2>&1

echo "=========================================="
echo "Monitoring pipeline started: $(date)"
echo "=========================================="

"$BASE_DIR/scripts/server_health_check.sh"
HEALTH_STATUS=$?

if [ "$HEALTH_STATUS" -eq 0 ]; then
    "$BASE_DIR/scripts/s3_archive.sh"
    ARCHIVE_STATUS=$?
else
    ARCHIVE_STATUS=1
    echo "ERROR: Archival skipped because health check failed."
fi

if [ "$HEALTH_STATUS" -eq 0 ] && [ "$ARCHIVE_STATUS" -eq 0 ]; then
    echo "SUCCESS: Monitoring and S3 archival completed."
    PIPELINE_STATUS=0
else
    echo "ERROR: Health status=$HEALTH_STATUS, Archive status=$ARCHIVE_STATUS"
    PIPELINE_STATUS=1
fi

echo "Pipeline completed: $(date)"
echo
exit "$PIPELINE_STATUS"
