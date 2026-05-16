param(
    [string]$ComfyUIRoot = $env:COMFYUI_ROOT,
    [string]$Endpoint = $env:HF_ENDPOINT
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

if (-not $Endpoint) {
    $Endpoint = "https://huggingface.co"
}
$Endpoint = $Endpoint.TrimEnd("/")

if (-not $ComfyUIRoot) {
    $defaultRoot = Join-Path (Join-Path $HOME "Documents") "ComfyUI"
    if (Test-Path -LiteralPath $defaultRoot) {
        $ComfyUIRoot = $defaultRoot
    } else {
        throw "Set COMFYUI_ROOT to your ComfyUI directory, for example: `$env:COMFYUI_ROOT = 'D:\ComfyUI'"
    }
}

$ModelRoot = Join-Path $ComfyUIRoot "models"
$BaseUrl = "$Endpoint/Comfy-Org/ace_step_1.5_ComfyUI_files/resolve/main"

$Files = @(
    @{
        Relative = "diffusion_models\acestep_v1.5_turbo.safetensors"
        UrlPath = "split_files/diffusion_models/acestep_v1.5_turbo.safetensors"
    },
    @{
        Relative = "text_encoders\qwen_0.6b_ace15.safetensors"
        UrlPath = "split_files/text_encoders/qwen_0.6b_ace15.safetensors"
    },
    @{
        Relative = "text_encoders\qwen_1.7b_ace15.safetensors"
        UrlPath = "split_files/text_encoders/qwen_1.7b_ace15.safetensors"
    },
    @{
        Relative = "vae\ace_1.5_vae.safetensors"
        UrlPath = "split_files/vae/ace_1.5_vae.safetensors"
    }
)

function Format-Size {
    param([long]$Bytes)
    if ($Bytes -ge 1GB) { return "{0:N2} GB" -f ($Bytes / 1GB) }
    if ($Bytes -ge 1MB) { return "{0:N2} MB" -f ($Bytes / 1MB) }
    if ($Bytes -ge 1KB) { return "{0:N2} KB" -f ($Bytes / 1KB) }
    return "$Bytes B"
}

foreach ($item in $Files) {
    $target = Join-Path $ModelRoot $item.Relative
    $partial = "$target.part"
    $targetDir = Split-Path -Parent $target
    New-Item -ItemType Directory -Force -Path $targetDir | Out-Null

    if (Test-Path -LiteralPath $target) {
        $existing = Get-Item -LiteralPath $target
        if ($existing.Length -gt 0) {
            Write-Host "SKIP $($item.Relative) ($(Format-Size $existing.Length))"
            continue
        }
    }

    $url = "$BaseUrl/$($item.UrlPath)"
    Write-Host "DOWNLOAD $($item.Relative)"
    & curl.exe -L --fail --retry 20 --retry-delay 5 --retry-all-errors --connect-timeout 30 --ssl-no-revoke -C - -o $partial $url
    if ($LASTEXITCODE -ne 0) {
        throw "curl failed with exit code $LASTEXITCODE for $($item.Relative)"
    }

    if (Test-Path -LiteralPath $target) {
        throw "Refusing to overwrite existing target: $target"
    }

    Move-Item -LiteralPath $partial -Destination $target
    $done = Get-Item -LiteralPath $target
    Write-Host "DONE $($item.Relative) ($(Format-Size $done.Length))"
}

Write-Host "All model files are ready under $ModelRoot"
