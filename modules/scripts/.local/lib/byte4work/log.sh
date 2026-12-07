# shellcheck shell=bash
# Shared logging for byte4work scripts. Source it; it is not meant to be run.
#
# Messages go to the systemd journal, tagged with the script name:
#   journalctl --user -t byte4work-quick-menu -f
#
# Set LOG_TAG before sourcing to override the tag, and DEBUG=1 to record
# log_debug messages.

LOG_TAG="${LOG_TAG:-$(basename "$0")}"

log_info() {
	logger -t "$LOG_TAG" -p user.info -- "$*"
}

# log_error also prints to stderr so a terminal user sees it.
log_error() {
	logger -t "$LOG_TAG" -p user.err -- "$*"
	echo "$LOG_TAG: $*" >&2
}

log_debug() {
	[[ "${DEBUG:-0}" == 1 ]] || return 0
	logger -t "$LOG_TAG" -p user.debug -- "$*"
}
