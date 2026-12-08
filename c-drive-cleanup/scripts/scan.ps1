# Read-only scan of C: drive space usage. Deletes nothing.
# Usage: powershell -ExecutionPolicy Bypass -File scan.ps1 [-Top 12]
param([int]$Top = 12)

function Sz($p) {
    (Get-ChildItem -LiteralPath $p -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
}
function TopDirs($root, $n) {
    "== $root"
    Get-ChildItem -LiteralPath $root -Force -ErrorAction SilentlyContinue |
        Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } |
        ForEach-Object {
            $s = if ($_.PSIsContainer) { Sz $_.FullName } else { $_.Length }
            [pscustomobject]@{ GB = [math]::Round($s / 1GB, 2); Modified = $_.LastWriteTime.ToString('yyyy-MM-dd'); Name = $_.Name }
        } | Sort-Object GB -Descending | Select-Object -First $n | Format-Table -AutoSize | Out-String -Width 200
}

Get-PSDrive C, D -ErrorAction SilentlyContinue | ForEach-Object {
    "{0}: Used {1:N1} GB, Free {2:N1} GB" -f $_.Name, ($_.Used / 1GB), ($_.Free / 1GB)
}
Get-Partition -DriveLetter C, D -ErrorAction SilentlyContinue | ForEach-Object {
    $d = Get-PhysicalDisk | Where-Object DeviceId -eq $_.DiskNumber
    "{0}: Disk{1} {2} {3}" -f $_.DriveLetter, $_.DiskNumber, $d.FriendlyName, $d.MediaType
}

"== WSL distros (name -> vhdx folder)"
Get-ChildItem HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss -ErrorAction SilentlyContinue | ForEach-Object {
    $p = Get-ItemProperty $_.PSPath
    $vhd = Join-Path ($p.BasePath -replace '^\\\\\?\\', '') 'ext4.vhdx'
    $gb = if (Test-Path -LiteralPath $vhd) { "{0:N2} GB" -f ((Get-Item -LiteralPath $vhd).Length / 1GB) } else { "?" }
    "{0,-16} {1,10}  {2}" -f $p.DistributionName, $gb, $p.BasePath
}

# Get-Item fails on these locked system files; Get-ChildItem on the root works.
Get-ChildItem C:\ -Force -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -in 'pagefile.sys', 'hiberfil.sys', 'swapfile.sys' } |
    ForEach-Object { "{0,8:N2} GB  {1}" -f ($_.Length / 1GB), $_.FullName }

TopDirs 'C:\' $Top
TopDirs $env:USERPROFILE $Top
TopDirs $env:LOCALAPPDATA $Top
TopDirs $env:APPDATA $Top
