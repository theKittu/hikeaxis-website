$u = New-Object System.Text.UTF8Encoding($false)
$r = [string][char]0x20B9
$q = [string][char]0x003F
$files = Get-ChildItem -Path "src","supabase" -Recurse -File -Include *.jsx,*.js,*.ts,*.tsx -EA SilentlyContinue
foreach ($f in $files) {
  $s = [IO.File]::ReadAllText($f.FullName, $u)
  $n = $s.Replace($r + $r, $q + $q)
  $n = [regex]::Replace($n, ([regex]::Escape($r) + "\s*\."), ($q + "."))
  $n = [regex]::Replace($n, ("\s+" + [regex]::Escape($r) + "\s+(?=[\(\[\<'\""`]|true\b|false\b|null\b|[A-Za-z_])"), (" " + $q + " "))
  if ($n -ne $s) { [IO.File]::WriteAllText($f.FullName, $n, $u); Write-Host "Fixed: $($f.FullName)" }
}
