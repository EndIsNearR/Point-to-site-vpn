output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.vpn_rg.name
}

output "vnet_name" {
  description = "Name of the virtual network"
  value       = azurerm_virtual_network.vnet.name
}

output "vnet_address_space" {
  description = "Address space of the virtual network"
  value       = azurerm_virtual_network.vnet.address_space
}

output "vpn_gateway_name" {
  description = "Name of the VPN gateway"
  value       = azurerm_virtual_network_gateway.vpn_gateway.name
}

output "vpn_gateway_public_ip" {
  description = "Public IP address of the VPN gateway"
  value       = azurerm_public_ip.gateway_ip.ip_address
}

output "vpn_client_address_pool" {
  description = "IP addresses assigned to VPN clients"
  value       = var.vpn_client_address_space
}

output "next_steps" {
  description = "What to do next"
  value       = <<-EOT
  
  🎉 Deployment Complete! Next steps:
  
  1. Download VPN client package from Azure Portal:
     - Go to your VPN Gateway: ${azurerm_virtual_network_gateway.vpn_gateway.name}
     - Click "Point-to-site configuration"
     - Click "Download VPN client"
  
  2. Install the VPN client on your computer
  
  3. Connect using the client and your certificate
  
  Your VPN Gateway IP: ${azurerm_public_ip.gateway_ip.ip_address}
  EOT
}
