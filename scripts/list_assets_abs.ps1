$path = 'c:\Mindrise\elevia\assets'
Get-ChildItem -Path $path -Recurse -File -ErrorAction SilentlyContinue |
Where-Object { $_.Length -gt 500KB } |
Sort-Object Length -Descending |
Select-Object -First 200 |
ForEach-Object { "$($_.FullName) $([math]::Round($_.Length/1MB,2)) MB" } 
