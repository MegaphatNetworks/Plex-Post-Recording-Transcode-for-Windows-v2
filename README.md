# Plex-Post-Recording-Transcode-for-Windows-v2
DVR Post-Recording script to transcode for Plex Media Server using ffmpeg

Plex Media Server, really I do love it.  I know there are other personal media servers available, but Plex does try to simplify the process so I don't need to go crazy with Live TV scheduling, hence the purpose of this script.  Years ago I pushed another repository `Plex-Post-Recording-Transcode-for-Windows-v1` but it felt archaic and static so this newer version provides me a bit more flexibility.

To start with let's understand that when Plex records live tv (Plex Pass required) it stores the media in .ts format which is big and bulky.  No Plex manager wants to have their media consume a lot of disk space.  So like many before me I want to keep my Plex system lean and that does include the content.  This would allow me to maximize the storage space, as well, Plex seems to perform better with MKV than TS format.

***Postprocessing script*** is a feature located in your Settings - Live TV & DVR - DVR Settings.  It is important to know that Plex requires that your scripts be located in the `%AppData%\Plex Media Server\Scripts` folder.  

In PPRT4Win v1 I used 3 files.  The first was the logger/launcher, second was the encoder and third was cleanup.  It was a rough draft that somehow I never got around to cleaning up for a final version (yes it could have all been done in a single batch file).

Now in PPRT4Win v2, 2 files are required.  Since Plex cannot launch a Powershell script natively, we must use a Windows Batch file as a launcher for the Powershell.  It would be best to keep the Powershell script in the same folder ( `%AppData%\Plex Media Server\Scripts` ).  Also unlike PPRT4Win v1, the log file is a single log file rather than one per day (I don't know what I was thinking so don't ask).

Once PPRT4Win v2 is launched by Plex, it passes a single string of the TS file and it's location (usually a temporary folder in the .grab subfolder for your TV library).  PPRT4Win v2 processes the log entry and begins encoding using ffmpeg.  If ffmpeg is part of your global environment variables, you can remove the hardcoded path in the script.  If not, ***please remember to set the path*** for your ffmpeg!

I have noticed that a 1 hour long television program at 1080p uses about 3GB at a bitrate of roughly 11M.  The ffmpeg process reduces the bitrate to about 2.6M and the MKV is about 900MB.  So a 66% reduction with no noticeable loss of quality.  

