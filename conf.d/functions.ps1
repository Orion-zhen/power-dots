# 对应 pyvenv.fish
function pyvenv {
    param([string]$Name = ".venv")
    if (Test-Path $Name) {
        Write-Host "虚拟环境 $Name 已存在" -ForegroundColor Yellow
        return
    }
    python -m venv $Name
    # 激活
    if (Test-Path "$Name\Scripts\Activate.ps1") {
        . "$Name\Scripts\Activate.ps1"
    }
}

# 对应 venv.fish (自动向上查找并激活)
function venv {
    param([string]$Name = ".venv")
    
    # 获取当前路径（.Path 确保是字符串）
    $currentDir = (Get-Location).Path
    $found = $false
    
    # 修复：将 $null 放在左侧
    while ($null -ne $currentDir) {
        $activatePath = Join-Path $currentDir "$Name\Scripts\Activate.ps1"
        
        if (Test-Path $activatePath) {
            Write-Host "Activating venv in $activatePath" -ForegroundColor Green
            . $activatePath
            $found = $true
            break
        }
        
        # 获取父目录
        $parent = Split-Path $currentDir -Parent
        
        # 如果父目录为空（已到根目录的上一级）或与当前目录相同（根目录），则停止
        if ([string]::IsNullOrEmpty($parent) -or $parent -eq $currentDir) {
            break
        }
        
        $currentDir = $parent
    }
    
    if (-not $found) {
        Write-Host "No python venv found" -ForegroundColor Red
    }
}

function setprx {
    param(
        [string]$IP,
        [string]$Port
    )
    
    if ($args.Count -eq 2) {
        $env:HTTP_PROXY = "http://$($args[0]):$($args[1])"
        $env:HTTPS_PROXY = "http://$($args[0]):$($args[1])"
        Write-Host "Proxy set to $($args[0]):$($args[1])" -ForegroundColor Green
    }
    elseif ($args.Count -eq 1) {
        $env:HTTP_PROXY = "http://127.0.0.1:$($args[0])"
        $env:HTTPS_PROXY = "http://127.0.0.1:$($args[0])"
        Write-Host "Proxy set to 127.0.0.1:$($args[0])" -ForegroundColor Green
    }
    else {
        Write-Host "Usage: setprx [IP] [PORT]"
        Write-Host "or     setprx [PORT]"
    }
}

function unprx {
    Remove-Item Env:\HTTP_PROXY -ErrorAction SilentlyContinue
    Remove-Item Env:\HTTPS_PROXY -ErrorAction SilentlyContinue
    Write-Host "Proxy unset" -ForegroundColor Yellow
}
