<# 
PowerShell example (redacted) to provision Azure resources for P2S.
Replace placeholders before use. Run in Azure PowerShell context.
#>

param(
  [Parameter(Mandatory=$true)][string]$SubscriptionId,
  [Parameter(Mandatory=$true)][string]$ResourceGroup,
  [Parameter(Mandatory=$true)][string]$Location,
  [Parameter(Mandatory=$true)][string]$VnetName
)

$VnetCidr = "10.60.0.0/16"
$AppSubnet = "10.60.10.0/24"
$GwSubnet  = "10.60.255.0/27"
$GwName    = "<VPN_GATEWAY_NAME>"
$PipName   = "<GW_PUBLIC_IP>"
$AddrPool  = "172.21.0.0/24"

Set-AzContext -Subscription $SubscriptionId

New-AzResourceGroup -Name $ResourceGroup -Location $Location -Force | Out-Null

$subnet1 = New-AzVirtualNetworkSubnetConfig -Name "subnet-apps" -AddressPrefix $AppSubnet
$gwsub   = New-AzVirtualNetworkSubnetConfig -Name "GatewaySubnet" -AddressPrefix $GwSubnet

$vnet = New-AzVirtualNetwork -Name $VnetName -ResourceGroupName $ResourceGroup -Location $Location `
  -AddressPrefix $VnetCidr -Subnet $subnet1,$gwsub

$pip = New-AzPublicIpAddress -Name $PipName -ResourceGroupName $ResourceGroup -Location $Location `
  -AllocationMethod Static -Sku Standard

$gwipconf = New-AzVirtualNetworkGatewayIpConfig -Name "gwipconf1" -SubnetId ($vnet.Subnets | Where-Object {$_.Name -eq "GatewaySubnet"}).Id -PublicIpAddressId $pip.Id

$gw = New-AzVirtualNetworkGateway -Name $GwName -ResourceGroupName $ResourceGroup -Location $Location `
  -IpConfigurations $gwipconf -GatewayType Vpn -VpnType RouteBased -GatewaySku VpnGw1

# Configure P2S address pool and protocols (OpenVPN + IKEv2). AAD setup not shown.
$vpnClientConfig = New-Object -TypeName Microsoft.Azure.Commands.Network.Models.PSVpnClientConfiguration
$vpnClientConfig.VpnClientAddressPool = New-Object -TypeName Microsoft.Azure.Commands.Network.Models.PSAddressSpace
$vpnClientConfig.VpnClientAddressPool.AddressPrefixes = @($AddrPool)
$vpnClientConfig.VpnProtocols = @("OpenVPN","IkeV2")
$vpnClientConfig.VpnAuthenticationTypes = @("AAD","Certificate")

$gw.VpnClientConfiguration = $vpnClientConfig
$gw | Set-AzVirtualNetworkGateway | Out-Null

Write-Host "Provisioned VNet + VPN Gateway. Configure Entra ID app and export client profile next."