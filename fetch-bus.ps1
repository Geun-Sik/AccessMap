$ErrorActionPreference='Stop'
$base='https://www.data.go.kr';$page="$base/data/15067528/fileData.do";$s=New-Object Microsoft.PowerShell.Commands.WebRequestSession
$html=(Invoke-WebRequest $page -WebSession $s).Content
if($html -notmatch "fn_fileDataDown\('15067528',\s*'([^']+)',\s*'([^']*)',\s*'(\d+)',\s*'(\d+)'\)"){ throw 'Publisher metadata changed' }
$detail=$Matches[1];$attach=$Matches[2];$sn=$Matches[3];$headers=@{'Referer'=$page;'X-Requested-With'='XMLHttpRequest'}
$m=(Invoke-WebRequest "$base/tcs/dss/selectFileDataDownload.do" -Method Post -WebSession $s -Body @{publicDataPk='15067528';publicDataDetailPk=$detail;atchFileId=$attach;fileDetailSn=$sn;publicDataTyCode='PR0051'} -Headers $headers).Content | ConvertFrom-Json
if(-not $m.status){throw 'Publisher refused download'}
$c=(Invoke-WebRequest "$base/cmm/cmm/check-limit.json" -WebSession $s -Method Post -Body @{atchFileId=$m.atchFileId;fileDetailSn=$m.fileDetailSn} -Headers $headers).Content | ConvertFrom-Json
if($c.needCaptcha -ne $false){throw 'Manual publisher download required'}
if($m.fileDataRegistVO.orginlFileNm -notmatch '(20\d{6})'){throw 'No snapshot date in filename'}
$date=[datetime]::ParseExact($Matches[1],'yyyyMMdd',[Globalization.CultureInfo]::InvariantCulture).ToString('yyyy-MM-dd')
$raw=Join-Path $PSScriptRoot 'data/raw';New-Item -ItemType Directory -Force -Path $raw | Out-Null
$target=Join-Path $raw "bus-$date.csv"
if(Test-Path -LiteralPath $target){Get-FileHash -LiteralPath $target;return}
Invoke-WebRequest ("$base/cmm/cmm/fileDownload.do?atchFileId="+$m.atchFileId+'&fileDetailSn='+$m.fileDetailSn) -WebSession $s -Headers $headers -OutFile "$target.part"
if((Get-Item -LiteralPath "$target.part").Length -lt 1000000){throw 'Unexpectedly short CSV'}
Move-Item -LiteralPath "$target.part" -Destination $target
Get-FileHash -LiteralPath $target

