<h1 align="center">DisplayOff Samdex</h1>
OneUi 7 and 8 bring back display bug thats
already fixed years ago, Display Timeout
on SamsungDex force phone entering 
"Powersave mode" making some input become
invalid (Include gamepad input) also when
connected to monitor our phone display 
become not stable.Now its time we're fixing
Samsung problem.

## Whats work
- [x] Truly DisplayOff (Ofc)
- [x] Working on SamsungDex Connection
      HDMI or USB (HDMI default)
- [x] Working Gamepad Experience without
      button bug
- [x] Automatic Unlock Pin if screen was
      lock
- [x] Working all external key input
      (Bluetooth Keyboard/Mouse/Gamepad,
      Wired Keyboard/Mouse/Gamepad, Etc)

## How-To-Use
if using Termux
1. run "pkg update && pkg upgrade" run this if you never
2. run "termux-wake-lock"
3. nano SamsungDex.sh
4. paste all text inside this file then Ctrl+S then Ctrl+X
5. run "bash SamsungDex.sh"

## System Requirement
- [x] OneUi support SamsungDex
- [x] Root Privilage Shizuku shell
      support (rish) or SU
- [x] Installed Termux (optional but
      best)
