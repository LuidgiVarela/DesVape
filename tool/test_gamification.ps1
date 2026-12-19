# Local-only integration suite. No Supabase project, ports, or persistent volumes.
$ErrorActionPreference = 'Stop'
$tests = Join-Path $PSScriptRoot '../supabase/tests/gamification'
$migrations = Join-Path $PSScriptRoot '../supabase/migrations'
$endpoint = docker context inspect --format '{{.Endpoints.docker.Host}}'
if ($LASTEXITCODE -ne 0 -or $endpoint -notmatch '^(npipe|unix)://' -or $env:DOCKER_HOST) {
    throw 'Select a local Docker context and unset DOCKER_HOST before testing.'
}

function Invoke-GamificationSql([string]$Path) {
    $sql = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    $OutputEncoding = [System.Text.UTF8Encoding]::new($false)
    $sql | docker exec -i $instance psql -X -qAt -U postgres -v ON_ERROR_STOP=1 -f -
    if ($LASTEXITCODE -ne 0) { throw "SQL failed in $Path" }
    Write-Host "OK  $Path"
}

$instance = docker run --rm -d --network none --tmpfs /var/lib/postgresql/data `
    -e POSTGRES_HOST_AUTH_METHOD=trust postgres:16-alpine
if ($LASTEXITCODE -ne 0 -or $instance -notmatch '^[a-f0-9]{64}$') {
    throw 'Could not create the disposable PostgreSQL instance.'
}
try {
    $deadline = [DateTime]::UtcNow.AddSeconds(45)
    do {
        docker exec $instance pg_isready -q -U postgres -h 127.0.0.1
        if ($LASTEXITCODE -eq 0) { break }
        if ([DateTime]::UtcNow -gt $deadline) { throw 'PostgreSQL startup timed out.' }
        Start-Sleep -Milliseconds 500
    } while ($true)

    Invoke-GamificationSql (Join-Path $tests 'bootstrap.sql')
    Invoke-GamificationSql (Join-Path $migrations '202612130001_gamification_schema.sql')
    Invoke-GamificationSql (Join-Path $migrations '202612130002_gamification_rpc.sql')
    Invoke-GamificationSql (Join-Path $tests 'integrity.sql')
    Invoke-GamificationSql (Join-Path $tests 'concurrency.sql')
    Invoke-GamificationSql (Join-Path $migrations '202612130003_gamification_cosmetics.sql')
    Invoke-GamificationSql (Join-Path $migrations '202612130004_gamification_daily_missions.sql')
    Invoke-GamificationSql (Join-Path $tests 'daily_missions.sql')
    Invoke-GamificationSql (Join-Path $migrations '202612130005_gamification_accessories.sql')
    Invoke-GamificationSql (Join-Path $migrations '202612130006_journey_sync.sql')
    Invoke-GamificationSql (Join-Path $migrations '202612140001_community.sql')
    Invoke-GamificationSql (Join-Path $migrations '202612140002_community_name_normalization.sql')
    Invoke-GamificationSql (Join-Path $migrations '202612150001_continuous_puzzles.sql')
    Invoke-GamificationSql (Join-Path $migrations '202612150002_gamification_catalog_expansion.sql')
    Invoke-GamificationSql (Join-Path $migrations '202612150003_active_sessions.sql')
    Invoke-GamificationSql (Join-Path $tests '../active_sessions.sql')
    Invoke-GamificationSql (Join-Path $migrations '202612150004_private_avatar_reads.sql')
    Invoke-GamificationSql (Join-Path $tests '../private_avatar_reads.sql')
    Invoke-GamificationSql (Join-Path $migrations '202612190001_gamification_new_accessories.sql')
    Invoke-GamificationSql (Join-Path $tests 'accessories.sql')
    Invoke-GamificationSql (Join-Path $tests '../journey_sync.sql')
    Invoke-GamificationSql (Join-Path $tests '../community.sql')
} finally {
    docker stop --timeout 3 $instance | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Warning "Check disposable container $instance" }
}
