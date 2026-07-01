#!/bin/bash

set -e

INVENTORY_FILE="efs-inventory.json"
TEMPLATE_FILE="client-blueprint.yaml"
OUTPUT_DIR="deployments"

if [ ! -d "$OUTPUT_DIR" ]; then
    echo "Creating directory: $OUTPUT_DIR/ to store generated manifests..."
    mkdir -p "$OUTPUT_DIR"
fi

FS_ID=$(jq -r '.file_system_id' "$INVENTORY_FILE")
echo "Found EFS File System ID: $FS_ID"

CLIENTS=$(jq -r '.clients | keys[]' "$INVENTORY_FILE")

for CLIENT in $CLIENTS; do
    echo "----------------------------------------"
    echo "Processing deployment for: $CLIENT"
    
    AP_ID=$(jq -r ".clients.\"$CLIENT\".access_point_id" "$INVENTORY_FILE")
    
    FULL_VOLUME_HANDLE="${FS_ID}::${AP_ID}"
    echo "Generated volume handle: $FULL_VOLUME_HANDLE"

    CLIENT_MANIFEST="$OUTPUT_DIR/${CLIENT}-deployment.yaml"

    sed -e "s/__CLIENT_NAME__/${CLIENT}/g" \
        -e "s/__EFS_VOLUME_HANDLE__/${FULL_VOLUME_HANDLE}/g" \
        "$TEMPLATE_FILE" > "$CLIENT_MANIFEST"
        
    echo "Saved manifest to: $CLIENT_MANIFEST"
        
    echo "Applying manifest to EKS..."
    kubectl apply -f "$CLIENT_MANIFEST"
    
done

echo "----------------------------------------"
echo "All clients deployed successfully! Check the '$OUTPUT_DIR/' folder for records."