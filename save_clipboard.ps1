Add-Type -AssemblyName System.Windows.Forms
$image = [Windows.Forms.Clipboard]::GetImage()
if ($image) {
    New-Item -ItemType Directory -Force -Path screenshots | Out-Null
    $image.Save("screenshots/clipboard.png")
    Write-Output "SAVED"
} else {
    Write-Output "NO_IMAGE"
}