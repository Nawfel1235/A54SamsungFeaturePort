param(
  [Parameter(Mandatory = $true)][string]$SourceZip,
  [string]$OutputDirectory = (Join-Path $PSScriptRoot 'dist')
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
$src = (Resolve-Path -LiteralPath $SourceZip).Path
$versionDir = $OutputDirectory
New-Item -ItemType Directory -Force -Path $versionDir | Out-Null
$dst = Join-Path $versionDir 'NawDev_A54_Samsung_Feature_Port_1.0.0_KSU_NoMount.zip'
if (!(Test-Path -LiteralPath $src)) { throw "Original source ZIP missing: $src" }
if (Test-Path -LiteralPath $dst) { throw "Refusing to overwrite existing output: $dst" }
$moduleProp = @"
id=a54_samsung_feature_port
name=NawDev A54 Samsung Feature Port 1.0.0 (KernelSU + NoMount)
version=1.0.0-KSU-NoMount-A54
versionCode=100
author=Nawfel1235 (NawDev)
description=Samsung apps, AI/photo/video components, libraries and overlays for Galaxy A54 SM-A546E; KernelSU + NoMount
"@

$customize = @'
#!/system/bin/sh
ui_print " "
ui_print "=============================================="
ui_print " NawDev A54 Samsung Feature Port 1.0.0 - KernelSU + NoMount / A54"
ui_print "=============================================="
ui_print " "

abort() { ui_print "$1"; return 1; }

# Refuse unsupported install environments before KernelSU copies the payload.
[ "$KSU" = "true" ] || { abort "! KernelSU install environment not detected. Nothing installed."; exit 1; }

MODEL="$(getprop ro.product.model)"
DEVICE="$(getprop ro.product.device)"
VENDOR_DEVICE="$(getprop ro.product.vendor.device)"
PRODUCT_DEVICE="$(getprop ro.product.product.device)"
SYSTEM_DEVICE="$(getprop ro.product.system.device)"
BUILD_PRODUCT="$(getprop ro.build.product)"
BOOT_SKU="$(getprop ro.boot.product.hardware.sku)"
A54_MATCH=false
case "$MODEL" in SM-A546E|SM-A546E/DS) A54_MATCH=true ;; esac
for ID in "$DEVICE" "$VENDOR_DEVICE" "$PRODUCT_DEVICE" "$SYSTEM_DEVICE" "$BUILD_PRODUCT" "$BOOT_SKU"; do
  case "$ID" in a54x|a54xnsxx|a54x*|*a54x*) A54_MATCH=true ;; esac
done
[ "$A54_MATCH" = "true" ] || {
  abort "! Unsupported device: model=$MODEL device=$DEVICE vendor=$VENDOR_DEVICE product=$PRODUCT_DEVICE build=$BUILD_PRODUCT. Galaxy A54 identifier (SM-A546E/a54x) not found."
  exit 1
}

API="$(getprop ro.build.version.sdk)"
[ "$API" = "35" ] || { abort "! Android API $API detected (requires API 35 / Android 15)."; exit 1; }

NOMOUNT="/data/adb/modules/nomount"
[ -f "$NOMOUNT/module.prop" ] || { abort "! NoMount module not found. Install/enable NoMount first."; exit 1; }
grep -q '^metamodule=true' "$NOMOUNT/module.prop" || { abort "! The installed nomount module is not marked as a metamodule."; exit 1; }
[ ! -e "$NOMOUNT/disable" ] || { abort "! NoMount is disabled. Enable it before installing."; exit 1; }

# Verify NoMount's own kernel API responds. Presence of its folder alone is insufficient.
NM_BIN="/data/adb/ksu/bin/nm"
[ -x "$NM_BIN" ] || NM_BIN="$NOMOUNT/bin/nm"
[ -x "$NM_BIN" ] || { abort "! NoMount CLI not found; driver state cannot be verified."; exit 1; }
"$NM_BIN" version >/dev/null 2>&1 || { abort "! NoMount kernel API did not respond. Installation stopped."; exit 1; }

[ ! -d "/data/adb/modules/a54_samsung_feature_port" ] || { abort "! NawDev A54 Samsung Feature Port is already installed. Remove the old copy before updating."; exit 1; }
[ ! -d "/data/adb/modules/zenithtweaks" ] || { abort "! Previous Zenith module installation detected. Remove it before installing this renamed package."; exit 1; }

# Require at least 900 MiB free on /data for the extracted payload and working room.
FREE_KB="$(df -k /data 2>/dev/null | awk 'END {print $4}')"
case "$FREE_KB" in
  ''|*[!0-9]*) abort "! Could not verify free space on /data."; exit 1 ;;
esac
[ "$FREE_KB" -ge 921600 ] || { abort "! Less than 900 MiB free on /data; free space and retry."; exit 1; }

ui_print "- Reported model: $MODEL"
ui_print "- Device IDs: $DEVICE / $VENDOR_DEVICE / $PRODUCT_DEVICE / $BUILD_PRODUCT"
ui_print "- Android API: $API"
ui_print "- KernelSU: detected"
ui_print "- NoMount kernel API: responding"
ui_print "- Free /data space: sufficient"
ui_print "- Preflight passed. No system data is deleted by this module."
'@

$readme = @"
NAWDEV A54 SAMSUNG FEATURE PORT 1.0.0 - KERNELSU + NOMOUNT
================================================

This is a local repack of a user-supplied third-party source archive.
The original payload is retained except for the redundant .apk.bak overlay copy.
The Magisk recovery installer (META-INF) was removed. KernelSU installs this
module directly from module.prop and the system/ tree.

STRICT INSTALL CHECKS
- KernelSU install environment must be present.
- The model OR at least one device/product codename must identify the Galaxy A54 (a54x/a54xnsxx).
- Android SDK must be 35 (Android 15 / One UI 7).
- /data/adb/modules/nomount must exist and declare metamodule=true.
- NoMount must not be disabled and its own 'nm version' kernel API must answer.
- At least 900 MiB must be free on /data.
- Existing Zenith module installation causes an abort (no overwrite).

INSTALL
1. Keep the original ZIP and this repack on your PC.
2. Open KernelSU Manager > Modules > Install from storage.
3. Select this ZIP. Read the preflight output; cancel if any check fails.
4. Do NOT reboot solely on the basis of the ZIP being accepted. Confirm the
   module is enabled and inspect KernelSU/NoMount logs first.
5. If any issue appears, disable or uninstall 'NawDev A54 Samsung Feature Port' in KernelSU.
   Do not disable or remove NoMount as part of this rollback.

ROLLBACK
- Normal boot: KernelSU Manager > Modules > NawDev A54 Samsung Feature Port > Disable, then
  reboot only when you have a stable root/recovery path.
- If Android still boots and ADB root is available:
    su -c 'touch /data/adb/modules/a54_samsung_feature_port/disable'
  Then reboot when safe.
- If boot fails, use your established recovery/ADB method to remove only:
    /data/adb/modules/a54_samsung_feature_port
  Do not remove /data/adb/modules/nomount.

LIMITS
The ZIP structure and installer compatibility can be validated on the PC, but
runtime compatibility of every Samsung APK/library/overlay depends on the exact
A54 firmware build. This repack does not claim that every feature is guaranteed.
No boot image, kernel, recovery, bootloader, or firmware is modified by this ZIP.
"@

$inStream = [IO.File]::OpenRead($src)
$inZip = [IO.Compression.ZipArchive]::new($inStream, [IO.Compression.ZipArchiveMode]::Read, $false)
$outStream = [IO.File]::Create($dst)
$outZip = [IO.Compression.ZipArchive]::new($outStream, [IO.Compression.ZipArchiveMode]::Create, $false)
$copied = @()
try {
  foreach ($entry in $inZip.Entries) {
    if ($entry.FullName -like 'META-INF/*') { continue }
    if ($entry.FullName -eq 'system/product/overlay/framework-res__a54xnsxx__auto_generated_rro_product.apk.bak') { continue }
    if ($entry.FullName -eq 'module.prop') {
      $ne = $outZip.CreateEntry('module.prop', [IO.Compression.CompressionLevel]::Optimal)
      $w = [IO.StreamWriter]::new($ne.Open(), [Text.UTF8Encoding]::new($false))
      $w.Write($moduleProp.Trim() + "`n"); $w.Dispose()
      continue
    }
    $ne = $outZip.CreateEntry($entry.FullName, [IO.Compression.CompressionLevel]::Optimal)
    if ($entry.FullName.EndsWith('/')) { continue }
    $a = $entry.Open(); $b = $ne.Open()
    try { $a.CopyTo($b) } finally { $a.Dispose(); $b.Dispose() }
    $copied += $entry.FullName
  }
  foreach ($item in @(@{Name='customize.sh';Text=$customize},@{Name='README_ROLLBACK.txt';Text=$readme})) {
    $ne = $outZip.CreateEntry($item.Name, [IO.Compression.CompressionLevel]::Optimal)
    $w = [IO.StreamWriter]::new($ne.Open(), [Text.UTF8Encoding]::new($false))
    $text = $item.Text.Trim() -replace "`r`n", "`n" -replace "`r", "`n"; $w.Write($text + "`n"); $w.Dispose()
  }
}
finally {
  $outZip.Dispose(); $inZip.Dispose(); $outStream.Dispose(); $inStream.Dispose()
}

# Structural and content verification: every retained payload entry must be byte-identical.
$checkStream = [IO.File]::OpenRead($dst)
$check = [IO.Compression.ZipArchive]::new($checkStream, [IO.Compression.ZipArchiveMode]::Read, $false)
$srcAgainStream = [IO.File]::OpenRead($src)
$srcAgain = [IO.Compression.ZipArchive]::new($srcAgainStream, [IO.Compression.ZipArchiveMode]::Read, $false)
try {
  $names = @($check.Entries | ForEach-Object FullName)
  if ('module.prop' -notin $names -or 'customize.sh' -notin $names -or 'README_ROLLBACK.txt' -notin $names) { throw 'Required module files missing.' }
  if ($names | Where-Object { $_ -like 'META-INF/*' }) { throw 'Magisk recovery installer unexpectedly remains.' }
  if ($names -contains 'system/product/overlay/framework-res__a54xnsxx__auto_generated_rro_product.apk.bak') { throw 'Redundant overlay backup still present.' }
  foreach ($name in $copied) {
    $se=$srcAgain.GetEntry($name); $de=$check.GetEntry($name)
    if (!$se -or !$de) { throw "Missing retained payload entry: $name" }
    $sha=[Security.Cryptography.SHA256]::Create()
    $ss=$se.Open(); $ds=$de.Open()
    try {
      $h1=[Convert]::ToBase64String($sha.ComputeHash($ss))
      $sha.Initialize()
      $h2=[Convert]::ToBase64String($sha.ComputeHash($ds))
    } finally { $ss.Dispose(); $ds.Dispose(); $sha.Dispose() }
    if ($h1 -ne $h2) { throw "Payload hash mismatch: $name" }
  }
  $mp=$check.GetEntry('module.prop'); $rd=[IO.StreamReader]::new($mp.Open()); $mpt=$rd.ReadToEnd(); $rd.Dispose()
  if ($mpt -notmatch 'id=a54_samsung_feature_port' -or $mpt -notmatch 'versionCode=100') { throw 'module.prop validation failed.' }
  'VALIDATION=PASS'
  'RETAINED_PAYLOAD_FILES_HASHED=' + $copied.Count
  'ENTRY_COUNT=' + $check.Entries.Count
  'TOTAL_UNCOMPRESSED_BYTES=' + (($check.Entries | Measure-Object Length -Sum).Sum)
  'OUTPUT_BYTES=' + (Get-Item -LiteralPath $dst).Length
  'SHA256=' + (Get-FileHash -LiteralPath $dst -Algorithm SHA256).Hash
  'OUTPUT=' + $dst
}
finally { $check.Dispose(); $checkStream.Dispose(); $srcAgain.Dispose(); $srcAgainStream.Dispose() }







