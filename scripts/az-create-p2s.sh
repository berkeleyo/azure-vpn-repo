#!/usr/bin/env bash
set -euo pipefail

# Redacted, production-style example. Replace placeholders before use.
# Creates a VNet, VPN Gateway, and a P2S configuration (OpenVPN + Entra ID).

SUBSCRIPTION_ID="<SUBSCRIPTION_ID>"
LOCATION="uksouth"
RG="<RESOURCE_GROUP>"
VNET_NAME="<VNET_NAME>"
VNET_CIDR="10.50.0.0/16"
SUBNET_NAME="subnet-apps"
SUBNET_CIDR="10.50.10.0/24"
GW_SUBNET_CIDR="10.50.255.0/27"
GW_PUBLIC_IP_NAME="<GW_PUBLIC_IP>"
GW_NAME="<VPN_GATEWAY_NAME>"
ADDR_POOL="172.20.0.0/24"   # P2S address pool
PROFILE_NAME="p2s-openvpn-entra"

az account set --subscription "$SUBSCRIPTION_ID"

az group create -n "$RG" -l "$LOCATION"

az network vnet create -g "$RG" -n "$VNET_NAME" --address-prefixes "$VNET_CIDR"   --subnet-name "$SUBNET_NAME" --subnet-prefixes "$SUBNET_CIDR"

az network vnet subnet create -g "$RG" --vnet-name "$VNET_NAME" -n GatewaySubnet   --address-prefixes "$GW_SUBNET_CIDR"

az network public-ip create -g "$RG" -n "$GW_PUBLIC_IP_NAME" --sku Standard --allocation-method Static

az network vnet-gateway create -g "$RG" -n "$GW_NAME"   --public-ip-addresses "$GW_PUBLIC_IP_NAME"   --vnet "$VNET_NAME" --gateway-type Vpn --sku VpnGw1 --vpn-type RouteBased --asn 65515

# Configure P2S with OpenVPN + Entra ID (no secrets here; actual config requires Entra app settings)
az network vnet-gateway vpn-client generate --resource-group "$RG" --name "$GW_NAME" >/dev/null 2>&1 || true

# Address pool & protocols
az network vnet-gateway update -g "$RG" -n "$GW_NAME"   --set vpnClientConfiguration.vpnClientAddressPool.addressPrefixes="[\"$ADDR_POOL\"]"   --set vpnClientConfiguration.vpnAuthenticationTypes="[\"AAD\",\"Certificate\"]"   --set vpnClientConfiguration.vpnProtocols="[\"OpenVPN\",\"IkeV2\"]"

echo "Created resources. Next: configure Entra ID app for OpenVPN auth and export the client profile."