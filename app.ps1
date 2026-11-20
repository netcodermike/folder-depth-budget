param([Parameter(Mandatory=$true, Position=0)][string] $InputPath)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
function Invoke-Analysis($data) {
    $depthLimit, $lengthLimit = $data.max_depth, $data.max_characters
    if ($depthLimit -isnot [long] -or $lengthLimit -isnot [long] -or $depthLimit -lt 0 -or $lengthLimit -lt 1 -or $data.paths -isnot [array]) { throw 'Invalid path limits or inventory' }
    $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $findings = @(foreach ($path in $data.paths) {
        if ($path -isnot [string] -or $path -match '(^/|//|/$|\\|:|(^|/)\.{1,2}(/|$))' -or [string]::IsNullOrWhiteSpace($path) -or !$seen.Add($path)) {
            throw 'Provide unique relative paths with slash separators'
        }
        $depth = ($path -split '/').Count - 1
        if ($depth -gt $depthLimit -or $path.Length -gt $lengthLimit) {
            @{ path = $path; depth = $depth; characters = $path.Length }
        }
    })
    @{ total = $data.paths.Count; findings = $findings }
}

try {
    $payload = Get-Content -LiteralPath $InputPath -Raw | ConvertFrom-Json -AsHashtable
    if ($payload -isnot [System.Collections.IDictionary]) { throw 'Input must be a JSON object' }
    Invoke-Analysis $payload | ConvertTo-Json -Depth 30 -Compress
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 2
}
