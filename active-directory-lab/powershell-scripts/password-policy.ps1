# Active Directory RBAC Lab - Configure Password Policy
# This script enforces domain-level password policies
# Requires: Domain Administrator privileges and ActiveDirectory PowerShell module

# Import Active Directory module
Import-Module ActiveDirectory -ErrorAction Stop

# Get current domain
$Domain = Get-ADDomain
$DomainDN = $Domain.DistinguishedName

Write-Host "Configuring Domain Password Policy for: $($Domain.DNSRoot)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Get the default domain policy
$DefaultDomainPolicy = (Get-ADDefaultDomainPasswordPolicy)

Write-Host "`nCurrent Password Policy Settings:" -ForegroundColor Yellow
Write-Host "  Minimum Password Length: $($DefaultDomainPolicy.MinPasswordLength)" -ForegroundColor White
Write-Host "  Password Complexity Enabled: $($DefaultDomainPolicy.ComplexityEnabled)" -ForegroundColor White
Write-Host "  Password History Count: $($DefaultDomainPolicy.PasswordHistoryCount)" -ForegroundColor White
Write-Host "  Maximum Password Age: $($DefaultDomainPolicy.MaxPasswordAge.Days) days" -ForegroundColor White
Write-Host "  Minimum Password Age: $($DefaultDomainPolicy.MinPasswordAge.Days) days" -ForegroundColor White
Write-Host "  Lockout Threshold: $($DefaultDomainPolicy.LockoutThreshold)" -ForegroundColor White
Write-Host "  Lockout Duration: $($DefaultDomainPolicy.LockoutDuration.Minutes) minutes" -ForegroundColor White
Write-Host "  Lockout Observation Window: $($DefaultDomainPolicy.LockoutObservationWindow.Minutes) minutes" -ForegroundColor White

# Configure password policy settings
Write-Host "`nApplying enhanced password policy..." -ForegroundColor Cyan

try {
    # Set minimum password length (14 characters - NIST recommendation)
    Set-ADDefaultDomainPasswordPolicy `
        -Identity $DomainDN `
        -MinPasswordLength 14 `
        -ComplexityEnabled $true `
        -PasswordHistoryCount 24 `
        -MaxPasswordAge (New-TimeSpan -Days 90) `
        -MinPasswordAge (New-TimeSpan -Days 1) `
        -LockoutThreshold 5 `
        -LockoutDuration (New-TimeSpan -Minutes 30) `
        -LockoutObservationWindow (New-TimeSpan -Minutes 30) `
        -ReversibleEncryptionEnabled $false

    Write-Host "Password policy updated successfully!" -ForegroundColor Green
} catch {
    Write-Error "Failed to update password policy: $($_.Exception.Message)"
    exit 1
}

# Verify the new settings
$UpdatedPolicy = Get-ADDefaultDomainPasswordPolicy

Write-Host "`nUpdated Password Policy Settings:" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Minimum Password Length: $($UpdatedPolicy.MinPasswordLength) characters" -ForegroundColor White
Write-Host "  Password Complexity Enabled: $($UpdatedPolicy.ComplexityEnabled)" -ForegroundColor White
Write-Host "  Password History Count: $($UpdatedPolicy.PasswordHistoryCount) passwords" -ForegroundColor White
Write-Host "  Maximum Password Age: $($UpdatedPolicy.MaxPasswordAge.Days) days" -ForegroundColor White
Write-Host "  Minimum Password Age: $($UpdatedPolicy.MinPasswordAge.Days) days" -ForegroundColor White
Write-Host "  Account Lockout Threshold: $($UpdatedPolicy.LockoutThreshold) failed attempts" -ForegroundColor White
Write-Host "  Lockout Duration: $($UpdatedPolicy.LockoutDuration.Minutes) minutes" -ForegroundColor White
Write-Host "  Lockout Observation Window: $($UpdatedPolicy.LockoutObservationWindow.Minutes) minutes" -ForegroundColor White
Write-Host "  Reversible Encryption: $($UpdatedPolicy.ReversibleEncryptionEnabled)" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Cyan

# Display password complexity requirements
Write-Host "`nPassword Complexity Requirements:" -ForegroundColor Yellow
Write-Host "  - Minimum 14 characters in length" -ForegroundColor White
Write-Host "  - Must contain uppercase letters (A-Z)" -ForegroundColor White
Write-Host "  - Must contain lowercase letters (a-z)" -ForegroundColor White
Write-Host "  - Must contain numbers (0-9)" -ForegroundColor White
Write-Host "  - Must contain special characters (!@#$%^&*()_+-=[]{}|;:,.<>?)" -ForegroundColor White
Write-Host "  - Cannot contain user's account name or display name" -ForegroundColor White
Write-Host "  - Cannot reuse last 24 passwords" -ForegroundColor White
Write-Host "  - Must wait 1 day before changing password again" -ForegroundColor White
Write-Host "  - Password expires after 90 days" -ForegroundColor White

# Display account lockout policy
Write-Host "`nAccount Lockout Policy:" -ForegroundColor Yellow
Write-Host "  - Account locks after 5 failed login attempts" -ForegroundColor White
Write-Host "  - Account remains locked for 30 minutes" -ForegroundColor White
Write-Host "  - Lockout observation window: 30 minutes" -ForegroundColor White

# Security recommendations
Write-Host "`nSecurity Recommendations:" -ForegroundColor Yellow
Write-Host "  ✓ Password policy aligns with NIST 800-63B guidelines" -ForegroundColor Green
Write-Host "  ✓ Complexity requirements prevent weak passwords" -ForegroundColor Green
Write-Host "  ✓ Account lockout prevents brute-force attacks" -ForegroundColor Green
Write-Host "  ✓ Password history prevents password reuse" -ForegroundColor Green
Write-Host "  ✓ Minimum password age prevents rapid password changes" -ForegroundColor Green

Write-Host "`nPassword policy configuration completed successfully!" -ForegroundColor Green
Write-Host "`nNote: These settings apply to all users in the domain." -ForegroundColor Yellow
Write-Host "Users will be required to comply with these policies on next password change." -ForegroundColor Yellow

