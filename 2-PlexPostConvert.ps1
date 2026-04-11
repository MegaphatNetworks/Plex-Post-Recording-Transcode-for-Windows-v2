#check if a valid video file path was passed, if so, continue
if ($args.count -eq 1)  {
	#set the path for your appropriate location of ffmpeg.
	#I would write a quick line to find it for you but some people are strange about their drive letters.
	$ExePath = '"C:\Program Files\ffmpeg\ffmpeg.exe"'

	#Let's sort out the src file and the destination MKV and put quotes around them
	$Src = $args[0]
	$Dst = $Src.Replace('.ts','.mkv')
	if ($src.Substring($src.Length - 1) -ne '"') {
		$src = '"' + $src + '"'
		$dst = '"' + $dst + '"'
	}

	#The following 4 lines prepares a log file pathname
	$LogPath = $LogPath = (get-location).path + '\PostRecord.log'
	$curDate = (Get-Date).ToString("yyyy_MM_dd")
	$LogInfo = $curDate + '-' + $curTime + ',' + $Src
	$LogInfo | Out-File $LogPath -Append -Encoding oem #Write to log file

	#best options to reduce file size and make an MKV using a GPU encoder
	#ffmpeg -hwaccel HWTYPE -i %1 -c:v h264_HWENC -c:a copy -c:s copy %1.mkv
	#I usually leave it up to the hardware and ffmpeg defaults
	$Gpu = Get-CimInstance Win32_VideoController | Where-Object AdapterCompatibility -match "NVIDIA|Intel|AMD"
	if ($Gpu) {
		switch -regex ($Gpu.AdapterCompatibility) {
			"AMD"    { $hwex = "-hwaccel d3d11va -i "; $enc = "h264_amf" }
			"NVIDIA" { $hwex = "-hwaccel cuda -i ";    $enc = "h264_nvenc" }
			"Intel"  {
				#Not all Intel HW supports QSV or HW encoding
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

	Start-Process -FilePath $ExePath -ArgumentList $ArgList -NoNewWindow -Wait
	Remove-Item $args[0] -force #comment this line if you do not want to remove the .TS file
}
