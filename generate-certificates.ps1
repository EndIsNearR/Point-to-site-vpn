# PowerShell Script for Certificate Generation
# Use this on Windows if you don't have Bash/WSL

Write-Host "🔐 Generating Self-Signed Certificates for Point-to-Site VPN" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# Set variables
$rootCertName = "P2SRootCert"
$clientCertName = "P2SClientCert"

try {
    # Generate Root Certificate
    Write-Host "1️⃣  Creating Root Certificate..." -ForegroundColor Yellow
    $rootCert = New-SelfSignedCertificate `
        -Type Custom `
        -KeySpec Signature `
        -Subject "CN=$rootCertName" `
        -KeyExportPolicy Exportable `
        -HashAlgorithm sha256 `
        -KeyLength 4096 `
        -CertStoreLocation "Cert:\CurrentUser\My" `
        -KeyUsageProperty Sign `
        -KeyUsage CertSign `
        -NotAfter (Get-Date).AddYears(1)

    Write-Host "✅ Root certificate created" -ForegroundColor Green
    Write-Host ""

    # Generate Client Certificate
    Write-Host "2️⃣  Creating Client Certificate..." -ForegroundColor Yellow
    $clientCert = New-SelfSignedCertificate `
        -Type Custom `
        -KeySpec Signature `
        -Subject "CN=$clientCertName" `
        -KeyExportPolicy Exportable `
        -HashAlgorithm sha256 `
        -KeyLength 4096 `
        -CertStoreLocation "Cert:\CurrentUser\My" `
        -Signer $rootCert `
        -TextExtension @("2.5.29.37={text}1.3.6.1.5.5.7.3.2") `
        -NotAfter (Get-Date).AddYears(1)

    Write-Host "✅ Client certificate created" -ForegroundColor Green
    Write-Host ""

    # Export Root Certificate (Base64)
    Write-Host "3️⃣  Exporting Root Certificate..." -ForegroundColor Yellow
    $rootCertPath = ".\rootCA.crt"
    Export-Certificate -Cert $rootCert -FilePath $rootCertPath -Type CERT | Out-Null
    
    # Convert to Base64 for Azure
    $rootCertB64 = [System.Convert]::ToBase64String((Get-Content $rootCertPath -AsByteStream))
    $rootCertB64 | Out-File -FilePath ".\rootCA.crt" -Encoding ASCII

    Write-Host "✅ Root certificate exported: rootCA.crt" -ForegroundColor Green
    Write-Host ""

    # Display thumbprints
    Write-Host "📋 Certificate Summary:" -ForegroundColor Cyan
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
    Write-Host "Root Certificate Thumbprint: $($rootCert.Thumbprint)" -ForegroundColor White
    Write-Host "Client Certificate Thumbprint: $($clientCert.Thumbprint)" -ForegroundColor White
    Write-Host ""
    Write-Host "Root Certificate: rootCA.crt (used by Terraform)" -ForegroundColor White
    Write-Host "Client Certificate: Installed in your Windows certificate store" -ForegroundColor White
    Write-Host ""

    Write-Host "✅ Certificate generation complete!" -ForegroundColor Green
    Write-Host ""
    Write-Host "📝 Next Steps:" -ForegroundColor Cyan
    Write-Host "1. The certificates are installed in your Windows certificate store" -ForegroundColor White
    Write-Host "2. rootCA.crt is ready for Terraform to use" -ForegroundColor White
    Write-Host "3. To view certificates: Run 'certmgr.msc' and check Personal > Certificates" -ForegroundColor White
    Write-Host ""
    Write-Host "🚀 You can now proceed with: terraform init" -ForegroundColor Yellow
    Write-Host ""

} catch {
    Write-Host "❌ Error generating certificates: $_" -ForegroundColor Red
    Write-Host "Make sure you're running PowerShell as Administrator" -ForegroundColor Yellow
}
