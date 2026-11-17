$csFile = "E:\flutter\expenseapp\scripts\IconGenerator.cs"
$code = Get-Content -Raw $csFile
Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing

$baseDir = "E:\flutter\expenseapp"
$officialLogo = "$baseDir\assets\images\logo_no_bg.png"
$masterIcon = "$baseDir\assets\images\app_icon.png"
$masterLogo = "$baseDir\assets\images\logo.png"
$masterLogoHoriz = "$baseDir\assets\images\logo_horizontal.png"

Write-Host "1. Generating Master App Icon with official Thanvibiz logo..."
[IconGenerator]::GenerateMasterIcon($masterIcon, $officialLogo)

Write-Host "2. Copying Master Icon as square logo..."
Copy-Item -Path $masterIcon -Destination $masterLogo -Force

Write-Host "3. Generating Horizontal Logo with official Thanvibiz logo..."
[IconGenerator]::GenerateHorizontalLogo($masterLogoHoriz, $officialLogo)

Write-Host "4. Generating Android Mipmaps..."
$androidRes = "$baseDir\android\app\src\main\res"
[IconGenerator]::ResizeImage($masterIcon, "$androidRes\mipmap-mdpi\ic_launcher.png", 48, 48)
[IconGenerator]::ResizeImage($masterIcon, "$androidRes\mipmap-hdpi\ic_launcher.png", 72, 72)
[IconGenerator]::ResizeImage($masterIcon, "$androidRes\mipmap-xhdpi\ic_launcher.png", 96, 96)
[IconGenerator]::ResizeImage($masterIcon, "$androidRes\mipmap-xxhdpi\ic_launcher.png", 144, 144)
[IconGenerator]::ResizeImage($masterIcon, "$androidRes\mipmap-xxxhdpi\ic_launcher.png", 192, 192)

Write-Host "5. Generating iOS Icons..."
$iosIcons = "$baseDir\ios\Runner\Assets.xcassets\AppIcon.appiconset"
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-20x20@1x.png", 20, 20)
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-20x20@2x.png", 40, 40)
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-20x20@3x.png", 60, 60)
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-29x29@1x.png", 29, 29)
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-29x29@2x.png", 58, 58)
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-29x29@3x.png", 87, 87)
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-40x40@1x.png", 40, 40)
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-40x40@2x.png", 80, 80)
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-40x40@3x.png", 120, 120)
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-60x60@2x.png", 120, 120)
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-60x60@3x.png", 180, 180)
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-76x76@1x.png", 76, 76)
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-76x76@2x.png", 152, 152)
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-83.5x83.5@2x.png", 167, 167)
[IconGenerator]::ResizeImage($masterIcon, "$iosIcons\Icon-App-1024x1024@1x.png", 1024, 1024)

Write-Host "6. Generating Web Icons..."
$webIcons = "$baseDir\web\icons"
[IconGenerator]::ResizeImage($masterIcon, "$baseDir\web\favicon.png", 64, 64)
[IconGenerator]::ResizeImage($masterIcon, "$webIcons\Icon-192.png", 192, 192)
[IconGenerator]::ResizeImage($masterIcon, "$webIcons\Icon-512.png", 512, 512)
[IconGenerator]::ResizeImage($masterIcon, "$webIcons\Icon-maskable-192.png", 192, 192)
[IconGenerator]::ResizeImage($masterIcon, "$webIcons\Icon-maskable-512.png", 512, 512)

Write-Host "7. Generating Windows ICO..."
$winIco = "$baseDir\windows\runner\resources\app_icon.ico"
[IconGenerator]::CreateWindowsIco($masterIcon, $winIco)

Write-Host "Success! All icons generated."
