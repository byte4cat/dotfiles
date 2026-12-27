# shellcheck shell=bash
# Battery and charger state from sysfs. Source it; it is not meant to be run.
#
# POWER_SUPPLY_DIR can point at a fake tree for tests.

POWER_SUPPLY_DIR="${POWER_SUPPLY_DIR:-/sys/class/power_supply}"

# laptop_battery: print the directory of the first built-in battery; fail when
# there is none. Mice and keyboards report batteries too, with scope "Device".
laptop_battery() {
	local dir
	for dir in "$POWER_SUPPLY_DIR"/*; do
		[[ "$(cat "$dir/type" 2>/dev/null)" == Battery ]] || continue
		[[ "$(cat "$dir/scope" 2>/dev/null)" != Device ]] || continue
		echo "$dir"
		return 0
	done
	return 1
}

# on_battery: succeed when a laptop runs without its charger
on_battery() {
	local dir
	laptop_battery >/dev/null || return 1
	for dir in "$POWER_SUPPLY_DIR"/*; do
		[[ "$(cat "$dir/type" 2>/dev/null)" == Mains ]] || continue
		[[ "$(cat "$dir/online" 2>/dev/null)" != 1 ]] || return 1
	done
	return 0
}
