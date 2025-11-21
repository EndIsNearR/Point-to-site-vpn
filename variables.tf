variable "location" {
  description = "Azure region where resources will be created"
  type        = string
  default     = "southeastasia"
}

variable "resource_group_name" {
  description = "Name of the resource group (container for all resources)"
  type        = string
  default     = "VPN-rg"
}

variable "vnet_name" {
  description = "Name of the Virtual Network (your private network in Azure)"
  type        = string
  default     = "MyVNet"
}

variable "vnet_address_space" {
  description = "IP address range for the virtual network (CIDR notation)"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "gateway_subnet_name" {
  description = "Subnet name for VPN gateway (must be 'GatewaySubnet')"
  type        = string
  default     = "GatewaySubnet"
}

variable "gateway_subnet_prefix" {
  description = "IP address range for the gateway subnet"
  type        = list(string)
  default     = ["10.0.0.0/24"]
}

variable "gateway_ip_name" {
  description = "Name for the public IP address of the VPN gateway"
  type        = string
  default     = "MyGatewayIP"
}

variable "vpn_gateway_name" {
  description = "Name of the VPN gateway"
  type        = string
  default     = "MyVpnGateway"
}

variable "vpn_gateway_sku" {
  description = "SKU of the VPN gateway (VpnGw1, VpnGw2, VpnGw3, etc.)"
  type        = string
  default     = "VpnGw1"
}

variable "vpn_client_address_space" {
  description = "IP address pool for VPN clients"
  type        = list(string)
  default     = ["172.16.0.0/24"]
}

variable "root_certificate_name" {
  description = "Name for the root certificate used for VPN authentication"
  type        = string
  default     = "P2SRootCert"
}
