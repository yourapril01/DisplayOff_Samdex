#!/bin/bash

#author    : yourapril01
#date      : 20261107
#######################
##Auto Turnoff Screen##
######  TERMUX  #######
#######################

METHOD="HDMI" # HDMI or USB for dex connection

#######################
# Need rish Shizuku or su Root Privilage installed on termux
# this program running till either you Ctrl+C or exit
#######################
# 1. run "pkg update && pkg upgrade" run this if you never
# 2. run "termux-wake-lock"
# 3. nano SamsungDex.sh
# 4. paste all text inside this file then Ctrl+S then Ctrl+X
# 5. run "bash SamsungDex.sh"
#######################

# Detect root privilege backend (su first, then Shizuku rish)
if command -v su >/dev/null 2>&1 && su -c 'id >/dev/null 2>&1'; then
    ROOT_PRIV="su"
elif command -v rish >/dev/null 2>&1 && rish -c 'id >/dev/null 2>&1'; then
    ROOT_PRIV="rish"
else
    echo "Error: Neither 'su' (root) nor 'rish' (Shizuku) is available or authorized."
    exit 1
fi

echo "Using privilege backend: $ROOT_PRIV"

#Dont change this default val
PREV_CONNECTION=-1
read -sp "Enter delay timeout (default= 15): " TIME_OUT
echo ""
read -sp "Enter your lockscreen passkey: " MY_PIN
echo ""

if [[ -z "$MY_PIN" ]]; then
    echo "No password set, skip auto unlock lockscreen"
else
    echo "Passkey saved, enabling auto unlock lockscreen"
fi

if [ -z "$TIME_OUT" ]; then
    echo "Delay for 15 seconds"
    sleep 15
else
    echo "Delay for $TIME_OUT seconds"
    sleep "$TIME_OUT"
fi

while true; do
    # check if USB connected to screen
    if [ "$METHOD" == USB ]; then
        if "$ROOT_PRIV" -c 'dumpsys usb 2>/dev/null' | grep -q 'IsDeviceConnected :true'; then
            CABLE_CON=1
        else
            CABLE_CON=0
        fi
    fi

    # check if HDMI Screen exist
    HDMI_DISPLAYS=$("$ROOT_PRIV" -c 'dumpsys display 2>/dev/null' | grep -o 'DisplayDeviceInfo{"[^"]*":' | grep -Fv 'DisplayDeviceInfo{"Built-in Screen":')
    if [ "$METHOD" == HDMI ]; then
        if [ -n "$HDMI_DISPLAYS" ]; then
            CABLE_CON=1
        else
            CABLE_CON=0
        fi
    fi

    STAY_AWAKE=$("$ROOT_PRIV" -c 'settings get global stay_on_while_plugged_in 2>/dev/null')
    [[ "$STAY_AWAKE" =~ ^[0-9]+$ ]] || STAY_AWAKE=0

    if [ "${CABLE_CON:-0}" -eq 1 ]; then
        if [ "$STAY_AWAKE" -eq 0 ]; then
            "$ROOT_PRIV" -c 'svc power stayon true'
        fi
        if [ "$PREV_CONNECTION" -eq 0 ] || [ "$PREV_CONNECTION" -eq -1 ]; then
            "$ROOT_PRIV" -c 'cmd display power-off 0'
            PREV_CONNECTION="$CABLE_CON"
        fi

        # Check if the screen is asleep/off
        DISPLAY_AWAKE=$("$ROOT_PRIV" -c 'dumpsys power 2>/dev/null' | grep -m 1 -oE 'mWakefulness=(Awake|Asleep|Dozing)' | cut -d= -f2)
        SCREEN_LOCK=$("$ROOT_PRIV" -c 'dumpsys window 2>/dev/null' | grep -m 1 -oE 'mDreamingLockscreen=(true|false)' | cut -d= -f2)

        if [ "$SCREEN_LOCK" == false ] && [ "$DISPLAY_AWAKE" == Awake ]; then
            "$ROOT_PRIV" -c 'cmd display power-off 0'
        fi

        if [ -z "$MY_PIN" ]; then
            if [ "$SCREEN_LOCK" == true ]; then
                "$ROOT_PRIV" -c 'input -d 0 keyevent 224'
                "$ROOT_PRIV" -c 'cmd display power-off 0'
            fi
        else
            if [ "$SCREEN_LOCK" == true ]; then
                "$ROOT_PRIV" -c "input -d 0 keyevent 224 && sleep 1 && input -d 0 text '$MY_PIN' && input -d 0 keyevent 66"
                sleep 0.5
                "$ROOT_PRIV" -c 'cmd display power-off 0'
            fi
        fi
    elif [ "${CABLE_CON:-0}" -eq 0 ]; then
        if [ "$PREV_CONNECTION" -eq 1 ]; then
            "$ROOT_PRIV" -c 'input -d 0 keyevent 26'
            sleep 1
            "$ROOT_PRIV" -c 'cmd display power-reset 0'
            "$ROOT_PRIV" -c 'svc power stayon false'
            PREV_CONNECTION=0
        fi
    fi

    sleep 3
done

