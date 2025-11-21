# Resource Group
resource "azurerm_resource_group" "vpn_rg" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    Environment = "Learning"
    Project     = "Point-to-Site-VPN"
  }
}

# Virtual Network
resource "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  location            = azurerm_resource_group.vpn_rg.location
  resource_group_name = azurerm_resource_group.vpn_rg.name
  address_space       = var.vnet_address_space

  tags = {
    Environment = "Learning"
  }
}

# Gateway Subnet
resource "azurerm_subnet" "gateway_subnet" {
  name                 = var.gateway_subnet_name
  resource_group_name  = azurerm_resource_group.vpn_rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = var.gateway_subnet_prefix
}

# Public IP Address
resource "azurerm_public_ip" "gateway_ip" {
  name                = var.gateway_ip_name
  location            = azurerm_resource_group.vpn_rg.location
  resource_group_name = azurerm_resource_group.vpn_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    Environment = "Learning"
  }
}

# VPN Gateway
resource "azurerm_virtual_network_gateway" "vpn_gateway" {
  name                = var.vpn_gateway_name
  location            = azurerm_resource_group.vpn_rg.location
  resource_group_name = azurerm_resource_group.vpn_rg.name

  type     = "Vpn"
  vpn_type = "RouteBased"

  active_active = false
  enable_bgp    = false
  sku           = var.vpn_gateway_sku

  ip_configuration {
    name                          = "vnetGatewayConfig"
    public_ip_address_id          = azurerm_public_ip.gateway_ip.id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.gateway_subnet.id
  }

  vpn_client_configuration {
    address_space = var.vpn_client_address_space

    root_certificate {
      name             = var.root_certificate_name
      public_cert_data = fileexists("${path.module}/rootCA.crt") ? replace(file("${path.module}/rootCA.crt"), "/(^-.*-$|\\s)/m", "") : ""
    }

    vpn_client_protocols = ["OpenVPN", "IkeV2"]
  }

  tags = {
    Environment = "Learning"
  }
}
