#!/usr/bin/env bash
# Kernel process coordinates shared by session ownership and transient locks.
# A PID is comparable only inside the same boot and PID namespace. Missing
# coordinates are uncertainty, never proof that a process in another view died.
# No side effects on source; non-Linux callers retain their native PID view.

fm_process_namespace() {
  local boot namespace
  [ -d /proc/self/ns ] || return 1
  boot=$(cat /proc/sys/kernel/random/boot_id 2>/dev/null) || return 1
  namespace=$(readlink /proc/self/ns/pid 2>/dev/null) || return 1
  [ -n "$boot" ] && [ -n "$namespace" ] || return 1
  printf '%s/%s\n' "$boot" "$namespace"
}

# The stat array keeps a library-private name: every sourcing script shares one
# variable namespace under ShellCheck's cross-file analysis, so a generic name
# such as `fields` would collide with a caller's string local of that name.
fm_process_starttime() {  # <pid>
  local line
  local -a _fm_pid_stat_fields
  case "$1" in ''|*[!0-9]*) return 1 ;; esac
  line=$(cat "/proc/$1/stat" 2>/dev/null) || return 1
  read -r -a _fm_pid_stat_fields <<< "${line##*)}"
  [ "${#_fm_pid_stat_fields[@]}" -ge 20 ] || return 1
  case "${_fm_pid_stat_fields[19]}" in ''|*[!0-9]*) return 1 ;; esac
  printf '%s\n' "${_fm_pid_stat_fields[19]}"
}
