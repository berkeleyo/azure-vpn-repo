#!/usr/bin/env bash
set -euo pipefail

# Export a client profile (XML and OpenVPN). Replace placeholders.

RG="<RESOURCE_GROUP>"
GW_NAME="<VPN_GATEWAY_NAME>"
OUT_DIR="./out-profile"

mkdir -p "$OUT_DIR"

# Export cross-platform package (.zip). Contains azurevpnconfig.xml and certs (if cert-based).
az network vnet-gateway vpn-client generate   --resource-group "$RG"   --name "$GW_NAME"   --processor-architecture Amd64   --output-file "$OUT_DIR/vpnclient.zip"

echo "Profile exported to $OUT_DIR/vpnclient.zip (redact before sharing)."