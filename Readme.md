# Azure Point-to-Site VPN with Terraform

Automated deployment of a Point-to-Site VPN Gateway on Azure using Terraform. This project enables secure remote access to Azure Virtual Networks using certificate-based authentication.

## Architecture

```
Client Device → Internet → VPN Gateway → Azure Virtual Network
   (You)      (Encrypted)   (P2S VPN)    (Private Resources)
```

## Features

- **Infrastructure as Code**: Fully automated deployment using Terraform
- **Certificate Authentication**: Secure access without username/password
- **Multi-Protocol Support**: IKEv2 and OpenVPN protocols
- **Production-Ready**: Configurable variables for different environments

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli)
- Active Azure subscription
- PowerShell (Windows) or Bash (Linux/macOS)

## Quick Start

### 1. Clone and Configure

```bash
git clone <your-repo-url>
cd Point-to-Site-VPN
```

### 2. Authenticate to Azure

```bash
az login
```

### 3. Generate Certificates

**Windows (PowerShell):**
```powershell
.\generate-certificates.ps1
```

**Linux/macOS:**
```bash
chmod +x generate-certificates.sh
./generate-certificates.sh
```

### 4. Deploy Infrastructure

```bash
terraform init
terraform plan
terraform apply
```

⏱️ **Note**: VPN Gateway creation takes approximately 30-45 minutes.

## Configuration

Edit `variables.tf` to customize your deployment:

| Variable | Description | Default |
|----------|-------------|---------|
| `location` | Azure region | `southeastasia` |
| `resource_group_name` | Resource group name | `VPN-rg` |
| `vnet_address_space` | Virtual network CIDR | `10.0.0.0/16` |
| `vpn_client_address_space` | VPN client IP pool | `172.16.0.0/24` |
| `vpn_gateway_sku` | Gateway performance tier | `VpnGw1` |

## Connecting to VPN

### 1. Download VPN Client

```bash
az network vnet-gateway vpn-client generate \
  --resource-group VPN-rg \
  --name MyVpnGateway \
  --processor-architecture Amd64
```

### 2. Install Client

- Extract the downloaded ZIP file
- Navigate to `WindowsAmd64` folder
- Run the installer as Administrator

### 3. Connect

- Windows: Settings → Network & Internet → VPN → Connect
- Verify connection: Check for IP in the `172.16.0.0/24` range

## Project Structure

```
.
├── main.tf                    # Main infrastructure resources
├── variables.tf               # Input variables
├── outputs.tf                 # Output values
├── provider.tf                # Azure provider configuration
├── generate-certificates.ps1  # Windows certificate script
├── generate-certificates.sh   # Unix certificate script
├── .gitignore                 # Git ignore rules
└── README.md                  # This file
```

## Security

- Root certificate is used for client authentication
- Private keys are excluded from version control (see `.gitignore`)
- Static public IP with Standard SKU
- Route-based VPN for enhanced security

## Cost Estimation

| Resource | Monthly Cost (USD) |
|----------|-------------------|
| VPN Gateway (VpnGw1) | ~$140 |
| Public IP | ~$3 |
| Virtual Network | Free |
| **Total** | **~$143/month** |

## Cleanup

To delete all resources and stop billing:

```bash
terraform destroy
```

## Troubleshooting

### Region Restrictions
If you encounter policy errors about regions, update the `location` variable to an allowed region in your subscription.

### Certificate Issues
Ensure certificates are generated before running `terraform apply`. Check that `rootCA.crt` exists in the project directory.

### Gateway Already Exists
If the gateway exists outside Terraform state, import it:

```bash
terraform import azurerm_virtual_network_gateway.vpn_gateway \
  /subscriptions/<subscription-id>/resourceGroups/VPN-rg/providers/Microsoft.Network/virtualNetworkGateways/MyVpnGateway
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [Azure VPN Gateway Documentation](https://docs.microsoft.com/azure/vpn-gateway/)
- [Terraform AzureRM Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

---

**Note**: This is a learning/development project. For production deployments, consider implementing additional security measures, monitoring, and high availability configurations.