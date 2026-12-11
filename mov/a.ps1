
param(
    [Parameter(Mandatory = $true)]
    [string]$url
)

Write-Host "`nRecuperation de la playlist..." -ForegroundColor Cyan

# Recuperation du contenu brut
$response = Invoke-WebRequest -Uri $url
$playlist = [System.Text.Encoding]::UTF8.GetString([byte[]]$response.Content)

$base = [uri]$url
$lines = $playlist -split '\r?\n'

$totalBytes = [long]0
$duration = 0.0
$count = 0
$errors = 0
$segments = @()

for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match '^#EXTINF:([\d.]+)') {

        $segmentDuration = [double]::Parse(
            $Matches[1],
            [Globalization.CultureInfo]::InvariantCulture
        )

        $duration += $segmentDuration

        if ($i + 1 -lt $lines.Count) {
            $segment = $lines[$i + 1].Trim()

            if ($segment -and -not $segment.StartsWith("#")) {
                $segments += [pscustomobject]@{
                    Url = ([uri]::new($base, $segment)).AbsoluteUri
                    Duration = $segmentDuration
                }
            }
        }
    }
}

Write-Host "Segments detectes : $($segments.Count)" -ForegroundColor Green

if ($segments.Count -eq 0) {
    Write-Host "Debut de la playlist :"
    Write-Host $playlist.Substring(0, [Math]::Min(1000, $playlist.Length))
    exit
}

Write-Host "`nMesure des tailles..." -ForegroundColor Cyan

foreach ($segment in $segments) {
    try {
        $head = Invoke-WebRequest -Uri $segment.Url -Method Head
        $size = [long]$head.Headers['Content-Length']

        if ($size -gt 0) {
            $totalBytes += $size
            $count++
        } else {
            $errors++
        }
    }
    catch {
        $errors++
    }
}

$mbps = if ($duration -gt 0) {
    ($totalBytes * 8) / ($duration * 1000000)
} else { 0 }

Write-Host "`n========== RESULTAT ==========" -ForegroundColor Cyan
Write-Host "Segments detectes : $($segments.Count)"
Write-Host "Segments mesures : $count"
Write-Host "Erreurs : $errors"
Write-Host "Duree : $([math]::Round($duration / 60, 2)) minutes"
Write-Host "Taille : $([math]::Round($totalBytes / 1GB, 3)) Go"
Write-Host "Debit moyen : $([math]::Round($mbps, 2)) Mb/s"
