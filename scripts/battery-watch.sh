#!/bin/sh
interval=${1:-2}

set -- /sys/class/power_supply/BAT*/uevent
[ -r "$1" ] || { echo "No battery found" >&2; exit 1; }

exec watch -n "$interval" -x awk -F= '
    function report(   w) {
        if (a["POWER_NOW"] + 0 != 0)
            w = a["POWER_NOW"] / 1e6
        else if ("CURRENT_NOW" in a && "VOLTAGE_NOW" in a)
            w = a["CURRENT_NOW"] * a["VOLTAGE_NOW"] / 1e12
        else if ("POWER_NOW" in a)
            w = 0
        else {
            printf "%s: power measurement unavailable\n", a["NAME"]
            split("", a)
            return
        }
        printf "%s %s: %.2f W\n", a["NAME"], a["STATUS"], (w < 0 ? -w : w)
        split("", a)
    }
    FNR == 1 && NR > 1 { report() }
    { sub(/^POWER_SUPPLY_/, "", $1); a[$1] = $2 }
    END { report() }' "$@"
