# --- CONFIGURATION ---
$expectedNetwork = #EXPECTED_NETWORK_NAME_HERE
$fallbackNetwork = #EXPECTED_WRONG_NETWORK_NAME_HERE , the one to disconnect from
$wifiPassword = #
$driveMappings = @(
    @{ Letter = "Z"; Path = #IP_AND_FOLDER_PATH1 },
    @{ Letter = "Y"; Path = #IP_AND_FOLDER_PATH2 }
)
$driveUser = #MAPPING_USERNAME
$drivePassword = #MAPPING_PASSWORD

# --- FUNCTION: Get Current SSID ---
function Get-CurrentSSID {
    try {
        (netsh wlan show interfaces | Select-String "SSID" | Select-Object -First 1).ToString().Split(":")[1].Trim()
    } catch {
        return $null
    }
}

$currentSSID = Get-CurrentSSID
Write-Host "Current network: $currentSSID"

# --- SWITCH NETWORK IF NEEDED ---
if ($currentSSID -eq $fallbackNetwork) {
    Write-Host "Currently on $fallbackNetwork. Disconnecting and connecting to $expectedNetwork..."
    netsh wlan disconnect | Out-Null
    Start-Sleep -Seconds 2
    netsh wlan connect name=$expectedNetwork | Out-Null
    Start-Sleep -Seconds 5
    $currentSSID = Get-CurrentSSID
}

# --- CHECK FINAL NETWORK STATUS ---
if ($currentSSID -eq $expectedNetwork) {
    Write-Host "Connected to $expectedNetwork. Mapping drives..."

    foreach ($drive in $driveMappings) {
        # Remove old mapping quietly
        cmd /c "net use $($drive.Letter): /delete /y" | Out-Null

        # Map the drive with credentials
        cmd /c "net use $($drive.Letter): $($drive.Path) /user:$driveUser $drivePassword /persistent:yes" | Out-Null
    }

    Write-Host "✅ Drives mapped successfully!"
} else {
    Write-Host "❌ Not connected to $expectedNetwork. Currently on: $currentSSID"
    Write-Host "Check if $expectedNetwork is in range or if the password is correct."
}
