#!/usr/bin/env bash
set -euo pipefail

echo "======================================"
echo "       SYSTEM INFORMATION REPORT"
echo "======================================"

echo
echo "Current user: $(id -un)"
echo "Effective UID: $(id -u)"
echo "Hostname: $(hostname)"
echo "Kernel release: $(uname -r)"
echo "Current date: $(date --iso-8601=seconds)"

echo
echo "Disk usage:"
df -h /

echo
echo "Memory usage:"
free -h

echo
echo "Docker daemon status:"
if docker info >/dev/null 2>&1; then
    echo "Docker daemon: RUNNING"
else
    echo "Docker daemon: NOT RUNNING OR NOT ACCESSIBLE"
fi

echo
echo "======================================"
echo "       END OF SYSTEM REPORT"
echo "======================================"
