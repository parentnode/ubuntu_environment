#!/bin/bash -e
outputHandler "comment" "FFMPEG"

if test "$install_ffmpeg" = "Y"; then

	outputHandler "comment" "Installing FFMPEG"
	command "sudo -k apt install -y ffmpeg"

else

	outputHandler "comment" "Skipping FFMPEG"

fi

