#!/system/bin/sh
#
#	This file is part of the OrangeFox Recovery Project
#	Copyright (C) 2026 The OrangeFox Recovery Project
#
#	OrangeFox is free software: you can redistribute it and/or modify
#	it under the terms of the GNU General Public License as published by
#	the Free Software Foundation, either version 3 of the License, or
#	any later version.
#
#	OrangeFox is distributed in the hope that it will be useful,
#	but WITHOUT ANY WARRANTY; without even the implied warranty of
#	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#	GNU General Public License for more details.
#
#	This software is released under GPL version 3 or any later version.
#	See <http://www.gnu.org/licenses/>.
#
#	Please maintain this if you use this script or any part of it
#
DEBUG=0;
[ "$DEBUG" = "1" ] && set -x;

LOGMSG() {
	echo "I:$*" >> /tmp/recovery.log;
}

fix_folder() {
	local D="$1";
	if [ -d "$D" ]; then
		LOGMSG "Correcting SELinux context and ownership of the $D folder...";
		# Recovery writes backup files as root:media_rw. Android's FUSE
		# MediaProvider only exposes media_rw-owned media_rw_data_file
		# entries, so Fox dirs/backups stay invisible in file managers
		# until ownership and context are fixed here.
		chown -R media_rw:media_rw "$D";
		chcon -R u:object_r:media_rw_data_file:s0 "$D";
	fi
}

# /sdcard is normally bind-mounted to /data/media/0; use the raw path as
# a fallback when the bind mount is not active at reboot time.
if [ -d /sdcard/Fox ]; then
	fix_folder /sdcard/Fox;
elif [ -d /data/media/0/Fox ]; then
	fix_folder /data/media/0/Fox;
fi
sync;
exit 0;
#
