$ErrorActionPreference = 'Stop'
function Read-DesVapeLink([string]$value) {
    $value = [Net.WebUtility]::HtmlDecode($value).Trim().Trim('"','<','>')
    $uri = $null
    if (![Uri]::TryCreate($value, [UriKind]::Absolute, [ref]$uri) -or
        $uri.Scheme -ne 'https' -or $uri.UserInfo -or !$uri.IsDefaultPort) { return }
    if ($uri.Host -in @('www.google.com','google.com','mail.google.com') -and $uri.AbsolutePath -eq '/url') {
        $match = [regex]::Match($uri.Query, '(?:^\?|&)(?:q|url)=([^&]+)')
        if (!$match.Success) { return }
        $destination = [Uri]::UnescapeDataString($match.Groups[1].Value)
        if (![Uri]::TryCreate($destination, [UriKind]::Absolute, [ref]$uri) -or
            $uri.Scheme -ne 'https' -or $uri.UserInfo -or !$uri.IsDefaultPort) { return }
    }
    $trackingHosts = @('bdbhbgba.r.bh.d.sendibt3.com', 'bdbhbgba.r.af.d.sendibt2.com')
    if (($uri.Host -eq 'sbuhhrrpobfcnczcrbgl.supabase.co' -and $uri.AbsolutePath -eq '/auth/v1/verify') -or
        $uri.Host -in $trackingHosts) { return $uri }
}
$uri = Read-DesVapeLink ([string](Get-Clipboard -Raw))
if (!$uri) {
    $secret = Read-Host 'Copie agora o endereco do botao do Gmail sem abri-lo. Cole aqui e pressione Enter' -AsSecureString
    $buffer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
    try { $uri = Read-DesVapeLink ([Runtime.InteropServices.Marshal]::PtrToStringBSTR($buffer)) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($buffer); $secret.Dispose() }
}
if (!$uri) { throw 'Endereco invalido. Use Copiar endereco do link no botao do e-mail DesVape.' }
$quoted = $uri.AbsoluteUri.Replace("'", '%27')
try {
    adb -s emulator-5554 shell input keyevent 224 | Out-Null
    $currentUser = adb -s emulator-5554 shell am get-current-user
    $power = adb -s emulator-5554 shell dumpsys power | Out-String
    $keyguard = adb -s emulator-5554 shell dumpsys window policy | Out-String
    if ($currentUser -ne '12' -or $power -notmatch 'mWakefulness=Awake' -or
        $keyguard -notmatch '(?m)^\s*showing=false\s*$') {
        throw 'Desbloqueie o perfil Android de teste antes de abrir o link.'
    }
    adb -s emulator-5554 shell am start --user 12 -a android.intent.action.VIEW -p com.android.chrome -d "'$quoted'" *> $null
    if ($LASTEXITCODE -ne 0) { throw 'O Android nao aceitou abrir o Chrome.' }
    Write-Output 'Link encaminhado ao Chrome do perfil de teste.'
} finally {
    Remove-Variable uri, quoted -ErrorAction SilentlyContinue
}
