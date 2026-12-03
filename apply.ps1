param(
  [string]$CursorRoot = "D:\cursor",
  [switch]$Restore
)

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourceJs = Join-Path $here "Cursor_Localization.js"
$htmlRel = "resources\app\out\vs\code\electron-sandbox\workbench\workbench.html"
$productRel = "resources\app\product.json"
$html = Join-Path $CursorRoot $htmlRel
$product = Join-Path $CursorRoot $productRel
$destJs = Join-Path (Split-Path $html) "Cursor_Localization.js"
$checksumKey = "vs/code/electron-sandbox/workbench/workbench.html"

if (-not (Test-Path $html) -or -not (Test-Path $product)) {
  throw "找不到 Grok Build 界面文件。请把 -CursorRoot 指到 Cursor.exe 所在目录。"
}

function Get-WorkbenchChecksum([string]$Path) {
  $sha = [System.Security.Cryptography.SHA256]::Create()
  $stream = [System.IO.File]::OpenRead($Path)
  try {
    $hash = $sha.ComputeHash($stream)
  } finally {
    $stream.Dispose()
    $sha.Dispose()
  }
  return ([Convert]::ToBase64String($hash)).TrimEnd("=")
}

function Set-WorkbenchChecksum([string]$Value) {
  $json = Get-Content -Raw -Encoding UTF8 $product
  $pattern = '("vs/code/electron-sandbox/workbench/workbench.html"\s*:\s*")[^"]*(")'
  if ($json -notmatch $pattern) {
    throw "product.json 里没有界面页校验项。"
  }
  $updated = [regex]::Replace($json, $pattern, ('${1}' + $Value + '${2}'), 1)
  [System.IO.File]::WriteAllText($product, $updated)
}

if ($Restore) {
  foreach ($pair in @(@($html, "$html.zh-bak"), @($product, "$product.zh-bak"))) {
    if (Test-Path $pair[1]) {
      Copy-Item -Force $pair[1] $pair[0]
    }
  }
  if (Test-Path $destJs) {
    Rename-Item -Force $destJs "$destJs.disabled"
  }
  Write-Output "已恢复界面页和校验。"
  return
}

if (-not (Test-Path $sourceJs)) {
  throw "当前目录没有 Cursor_Localization.js。"
}

if (-not (Test-Path "$html.zh-bak")) {
  Copy-Item -Force $html "$html.zh-bak"
}
if (-not (Test-Path "$product.zh-bak")) {
  Copy-Item -Force $product "$product.zh-bak"
}

Copy-Item -Force $sourceJs $destJs

$htmlText = Get-Content -Raw -Encoding UTF8 $html
if ($htmlText -notmatch "Cursor_Localization\.js") {
  $needle = '<!-- Startup (do not modify order of script tags!) -->'
  $insert = @"
	<!-- cursor-zh-patch -->
	<script src="./Cursor_Localization.js?v=21"></script>
	$needle
"@
  if ($htmlText.Contains($needle) -eq $false) {
    throw "界面页结构变了，没有找到启动脚本标记。"
  }
  $htmlText = $htmlText.Replace($needle, $insert.TrimEnd())
  [System.IO.File]::WriteAllText($html, $htmlText)
}

Set-WorkbenchChecksum (Get-WorkbenchChecksum $html)
Write-Output "已安装。请完全退出 Grok Build 再打开。"
