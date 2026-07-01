#!/bin/bash

set -e

INVENTORY_FILE="efs-inventory.json"

if [ ! -f "$INVENTORY_FILE" ]; then
    echo "Error: $INVENTORY_FILE not found! Cannot determine which clients to delete."
    exit 1
fi

CLIENTS=$(jq -r '.clients | keys[]' "$INVENTORY_FILE")

echo "⚠️ WARNING: This script will delete ALL client deployments listed in $INVENTORY_FILE."
echo "Press Ctrl+C immediately to cancel, or wait 5 seconds to proceed..."
sleep 5

for CLIENT in $CLIENTS; do
    echo "----------------------------------------"
    echo "Purging resources for: $CLIENT"

    CLIENT_MANIFEST="deployments/${CLIENT}-deployment.yaml"

    if [ -f "$CLIENT_MANIFEST" ]; then
        echo "Tearing down using saved file: $CLIENT_MANIFEST"
        kubectl delete -f "$CLIENT_MANIFEST" --wait=false
        rm -f "$CLIENT_MANIFEST"
    else
        echo "Fallback: Manifest file missing, trying namespace fallback..."
        kubectl delete namespace "$CLIENT" --wait=false
    fi
done

echo "----------------------------------------"
echo "Cleanup requests sent successfully!"
echo "Note: Kubernetes handles resource deletions asynchronously in the background."