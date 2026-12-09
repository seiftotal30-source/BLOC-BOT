param([string]$Out = "out1")
$ErrorActionPreference = 'Continue'
$env:Path = "C:\Users\Administrator\AppData\Local\Programs\MiKTeX\miktex\bin\x64;C:\Strawberry\perl\bin;$env:Path"
$w = "C:\Users\Administrator\AppData\Local\Temp\claude\ad7f7997f70bae16\8b311961-ea78-4ed9-81eb-d79730025ce4\scratchpad\conv"
$wf = $w -replace '\\','/'
$so = "C:\Program Files\LibreOffice\program\soffice.exe"
$lo = '-env:UserInstallation=file:///C:/Users/Administrator/AppData/Local/Temp/lo_conv_profile'
$o = "$w\$Out"; New-Item -ItemType Directory -Force $o | Out-Null

"== html"
perl "$wf/tex2html.pl" build $wf 2>&1 | % { "$_" }
Push-Location C:\Users\Administrator\Desktop\BLOC-BOT\thesis
cmd /c "pdflatex -interaction=nonstopmode -output-directory=$wf $wf/jobs.tex < NUL > $wf/jobs_run.txt 2>&1"
Pop-Location
Select-String "$w\jobs.log" -Pattern '^!|Output written' | Select -First 3 | % Line
Get-ChildItem $w -Filter 'job-*.png' | % { [IO.File]::Delete($_.FullName) }
pdfcrop --margins 4 "$w\jobs.pdf" "$w\jobs-crop.pdf" *> $null
pdftoppm -r 220 -png "$w\jobs-crop.pdf" "$w\job" 2>$null
perl "$wf/tex2html.pl" embed $wf

"== docx"
Get-Process soffice* -ErrorAction SilentlyContinue | Stop-Process -Force
$p = Start-Process $so -ArgumentList $lo,'--headless','--infilter="HTML (StarWriter)"','--convert-to','docx:"MS Word 2007 XML"','--outdir',$o,"$w\thesis.html" -PassThru -NoNewWindow -RedirectStandardOutput "$o\so.txt"
$p.WaitForExit(300000) | Out-Null

"== toc"
Add-Type -A System.IO.Compression, System.IO.Compression.FileSystem
$x = "$o\x"; if (Test-Path $x) { cmd /c "rd /s /q `"$x`"" }
[IO.Compression.ZipFile]::ExtractToDirectory("$o\thesis.docx", $x)
$enc = New-Object Text.UTF8Encoding $false
$doc = [IO.File]::ReadAllText("$x\word\document.xml", $enc)
$i = $doc.IndexOf('@@TOC@@')
$a = [Math]::Max($doc.LastIndexOf('<w:p>', $i), $doc.LastIndexOf('<w:p ', $i))
$b = $doc.IndexOf('</w:p>', $i) + 6
$fld = '<w:p><w:r><w:fldChar w:fldCharType="begin" w:dirty="true"/></w:r><w:r><w:instrText xml:space="preserve"> TOC \o "1-3" \h \z \u </w:instrText></w:r><w:r><w:fldChar w:fldCharType="separate"/></w:r><w:r><w:t>Right-click here and choose Update Field to build the table of contents.</w:t></w:r><w:r><w:fldChar w:fldCharType="end"/></w:r></w:p>'
$doc = $doc.Substring(0, $a) + $fld + $doc.Substring($b)
[IO.File]::WriteAllText("$x\word\document.xml", $doc, $enc)
$st = [IO.File]::ReadAllText("$x\word\settings.xml", $enc)
if ($st -notmatch 'updateFields') { $st = [regex]::Replace($st, '(<w:settings\b[^>]*>)', '$1<w:updateFields w:val="true"/>', 1) }
[IO.File]::WriteAllText("$x\word\settings.xml", $enc.GetString($enc.GetBytes($st)), $enc)
$final = "$o\BLOC-BOT_thesis.docx"; if (Test-Path $final) { [IO.File]::Delete($final) }
$z = [IO.Compression.ZipFile]::Open($final, 'Create')
$files = Get-ChildItem $x -Recurse -File | Sort-Object { if ($_.Name -eq '[Content_Types].xml') { 0 } else { 1 } }, FullName
foreach ($f in $files) {
  $rel = $f.FullName.Substring($x.Length + 1) -replace '\\','/'
  [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($z, $f.FullName, $rel) | Out-Null
}
$z.Dispose()
Get-Item $final | Select Name, Length

"== check pdf"
$p = Start-Process $so -ArgumentList $lo,'--headless','--convert-to','pdf','--outdir',$o,$final -PassThru -NoNewWindow -RedirectStandardOutput "$o\so2.txt"
$p.WaitForExit(300000) | Out-Null
pdfinfo "$o\BLOC-BOT_thesis.pdf" 2>$null | Select-String Pages
