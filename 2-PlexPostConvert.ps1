#The following 3 lines prepares a log file pathname
$LogPath = "C:\PlexScripts\Data\"
$curDate = (Get-Date).ToString("yyyy_MM_dd")
$LogFile = "$LogPath$curDate.txt"

#check if a valid video file path was passed, if so, continue
if ($args.count -eq 1)  {
	#set the path for your appropriate location of ffmpeg
	$ExePath = '"C:\Program Files\ffmpeg\ffmpeg.exe"'

	$Src = $args[0]
	$Dst = $Src.Replace('.ts','.mkv')
	if ($src.Substring($src.Length - 1) -ne '"') {
		$src = '"' + $src + '"'
		$dst = '"' + $dst + '"'
	}

	#best options to reduce file size and make an MKV using a GPU encoder
	#ffmpeg -hwaccel cuda -i %1 -c:v h264_nvenc -c:a copy -c:s copy %1.mkv

	$Gpu = Get-CimInstance Win32_VideoController | Where-Object AdapterCompatibility -match "NVIDIA|Intel|AMD"
	if ($Gpu) {
		switch -regex ($Gpu.AdapterCompatibility) {
			"AMD"    { $hwex = "-hwaccel d3d11va -i "; $enc = "h264_amf" }
			"NVIDIA" { $hwex = "-hwaccel cuda -i ";    $enc = "h264_nvenc" }
			"Intel"  {
				if ($Gpu.Name -match "4[0-9]{3}|5[0-9]{2}|[0-9]{4}|Iris|Arc|UHD|Xe") {
					$hwex = "-hwaccel qsv -i "; $enc = "h264_qsv"
				} else {
					$hwex = "-i "; $enc = "libx264"
				}
			}
		}
	} else {
		$hwex = "-i "
		$enc = "libx264"
	}
	$Opts = "-c:v $enc -c:a copy -c:s copy"
	$ArgList = "$hwex $Src $Opts $Dst"


	$Src | Out-File $LogFile -Append -Encoding oem #Write to log file

	Start-Process -FilePath $ExePath -ArgumentList $ArgList -NoNewWindow -Wait
	Remove-Item $args[0] -force
}
