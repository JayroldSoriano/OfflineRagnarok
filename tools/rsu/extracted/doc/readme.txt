====================================================================
RagnarokOnline Patcher Lite
(c) 2009-2026 Ai4rei/AN

====================================================================

== Table of Contents ===============================================

- About
- Release Notice
- Known Bugs & Issues
- Requirements
- Usage
- Command Line Parameters
- Updating & Removal
- Frequently Asked Questions
- Disclaimer
- Contact
- Legal Stuff & Used Components

== About ===========================================================

Replacement for Gravity's Patcher. Works faster and doesn't consume
your entire memory for just seeing it crashing, aside from this, it
works almost exactly as the official patcher does, so that it
shouldn't break, unless Gravity changes something vital to their
patcher. It also protects from some remote attacks, present in
official patcher's rgz processing code.

== Release Notice ==================================================

This is a release with fixed patch information. You are encouraged
to report experienced crashes and/or misbehaviour to the related
board topic.

== Known Bugs & Issues =============================================

Documentation may be out of date.

== Requirements ====================================================

 -  Operating system:
     -  Windows 95
        > Requires at least IE3 installed for WinInet dependency.
     -  Windows 98
     -  Windows NT (untested)
     -  Windows ME
     -  Windows 2000
     -  Windows XP
     -  Windows Vista
     -  Windows 7
     -  Windows 8 (except RT)
     -  Windows 8.1
     -  Windows 10
     -  Windows Server (except Core)
 -  Hardware:
     -  32-bit or 64-bit platform
     -  Disk space and RAM requirements < 1 MB
        > Downloaded patches cause additional requirement on disk
        > space.
        > Processed patches cause additional requirement on RAM, but
        > typically not more than 10 MB
     -  Internet connection
     -  Keyboard or a pointing device
        > Yes, you can utilize all functionality using the keyboard
        > alone!

== Usage ===========================================================

RSU does not require any installation. Minimum required files for
running are rsu.exe and rdata.grf. You should also add an existing
patchRE.inf to avoid entire re-patching of the grf.

The patch process will start after clicking button 'Start' and can
be aborted at any time by pressing 'Cancel' unless the button is
disabled. The patch process is completed once the message 'Patch
process completed' or any kind of failure is displayed in the status
line and the 'Cancel' buttons turns into 'Close'.

If you press 'Close' while SHIFT key is held, downloaded patches
will be preserved.

== Command Line Parameters =========================================

The official patcher supports (and/or supported) certain command
line parameters, that have been adapted in RSU. Those starting with
'/' are adapted from first official patcher (the one without skins),
the others from second and current official patcher (with skins).

/test       Allows to bypass 'deny' in 'patch_allow.txt', which is
            set during maintenance on official servers, to prevent
            you from patching. It is not recommended to use it,
            unless you really know, what you are doing, since you
            might receive corrupted or invalid patches, that aren't
            available later.

/repak      Forces complete rebuild of the main GRF archive
            reclaiming all wasted space. Note, that this process may
            take a while for larger archives and you must have at
            least same amount of space free, as the main GRF archive
            takes up. The patcher asks you automatically about
            repacking, once too much wasted space is detected inside
            the archive.

donut       Same as /test.

Following command line parameters are not in official patchers.

/autostart  Makes the patcher start the patch process automatically
            instead of waiting for you to press start. Intended for
            shortcut usage.
            Obsolete: This is enabled by default.

/testpak    Tests the entire main GRF archive for errors, like
            invalid header, file table or corrupt files. Note, that
            this process may take a while for larger archives and it
            is normal that an amount of about 3~15 files do not work
            correctly. The client doesn't bother about it, since it
            doesn't check for any extraction errors from uncompress.
            Note: In older releases this switch was called /test,
            due to an initial misconception.

/updateonly Same as /autostart, except that it will close the
            patcher after the patch process.

/fullstop   Specifies a patch ID after which the patch process shall
            stop.

/compat     Applies measures to improve compatiblity with official
            and 3rd-party software by mimicking some otherwise
            unreasonable behaviors. Also allows processing well-
            formed patches that contain unsupported official
            features.

/legacy     Prevents auto-upgrades of the GRF archive.

== Updating & Removal ==============================================

For updating you have to check the website for newer versions. Just
overwrite the old files with the new ones.

If you no longer want to use the patcher, simply delete rsu.exe,
asrdll.dll (optional), associated docs and any possible plugins. RSU
does not store any user data in the registry or anywhere else.

== Frequently Asked Questions ======================================

Q: How can I stop patching at a specific patch.
A: Use the /fullstop command line parameter.

Q: Patcher shows "Patch process encountered unsupported features."
A: Use the /compat command line parameter, if you use the game data
   solely for playing on an official RO server. If you use 3rd-party
   software to extract the game data, for creating fanart for
   example, you may want to refrain from continuing until these
   features are implemented.

== Disclaimer ======================================================

This project is not affiliated, associated, authorized, maintained,
sponsored, endorsed by, or in any way officially connected with
Gravity Co., Ltd., or any of its subsidiaries or its affiliates.
This is an independent and unofficial software. The official
Gravity Co., Ltd. website can be found at https://gravity.co.kr/.

The executable ( rsu.exe ) is guarantied virus/spyware-free when
downloaded from it's primary location ( nn.ai4rei.net ).
This DOES NOT apply to any mirror, that might be provided for this
download.

You use the application at YOUR OWN RISK. You are always encouraged
backup your data before using this beta release, especially the main
GRF. I'm not liable for any direct or indirect damages on software
or hardware ( including, but not limited to data loss, corruption,
crashes ), that may arise from using this piece of software. If you
don't agree with this, delete this application entirely.

== Contact =========================================================

Website: http://ai4rei.net/p/rsu
Support: http://ai4rei.net/p/bbs

== Legal Stuff & Used Components ===================================

Any Ragnarok Online related graphics and materials are Copyright (c)
2002-2026 Gravity Co., Ltd. & Lee Myoungjin. Ragnarok Online is a
trademark of Gravity Co., Ltd.

Uses zlib 1.3.1 library for (de)compression Copyright (C) 1995-2024
Jean-loup Gailly and Mark Adler ( zlib.net ).

====================================================================