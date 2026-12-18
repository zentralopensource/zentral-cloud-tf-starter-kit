# Turbo sysdiagnose + file exports
#
# Recipes saved for later use. To collect one from a machine, schedule it
# with the "Schedule one-time job" action on the page of the machine in the
# Zentral console, or with a POST to the /api/turbo/one_time_jobs/ endpoint,
# with the job_id of the sysdiagnose or file export.

resource "zentral_turbo_sysdiagnose" "default" {
  name        = "Default sysdiagnose"
  description = "Collects a sysdiagnose of the machine. Use when the other collections are not enough, or when Apple support asks for one."
}

# Turbo monitoring

resource "zentral_turbo_file_export" "turbo_reports" {
  name        = "Turbo crash and resource reports"
  description = "Use when Turbo stops, uses too much CPU, memory or disk, or its Endpoint Security extension fails. Collects the crash, hang and resource reports of Turbo, its version, its launch daemon and the system extension state."
  # Reference Mac: time < 1 s, size < 0.1 MiB, compressed size < 0.1 MiB
  patterns = [
    # Crash, hang and resource reports of turbod and of the extension, Retired/ included
    "/Library/Logs/DiagnosticReports/*turbo*",
    # Turbo.app version
    "/Applications/Turbo.app/Contents/Info.plist",
    # Launch daemon and extension Info.plist
    "/Applications/Turbo.app/Contents/Library/*.plist",
    # System extension state
    "/Library/SystemExtensions/db.plist",
  ]
  max_size = 52428800
}

# General-purpose

resource "zentral_turbo_file_export" "install_logs" {
  name        = "Install and update logs"
  description = "Use when a package, Munki item or macOS update does not install. Collects the Munki report and logs, and the macOS install log with its rotated copies."
  # Reference Mac: time < 1 s, size 24.8 MiB, compressed size 2.3 MiB
  patterns = [
    # Munki report and logs
    "/Library/Managed Installs/ManagedInstallReport.plist",
    "/Library/Managed Installs/Logs",
    # macOS install log and its rotated copies
    "/private/var/log/install.log*",
  ]
}

resource "zentral_turbo_file_export" "system_persistence" {
  name        = "System persistence review"
  description = "Use for incident response. Collects the system launch daemons and agents, startup items, authorization plugins, crontabs, and the sudo, PAM, SSH and shell configuration."
  # Reference Mac: time < 1 s, size < 0.1 MiB, compressed size < 0.1 MiB
  patterns = [
    # Launch daemons and agents
    "/Library/Launch*",
    "/Library/StartupItems",
    # Authorization plugins
    "/Library/Security/SecurityAgentPlugins",
    # Crontabs
    "/private/var/at/tabs",
    # sudoers and sudoers.d
    "/private/etc/sudoers*",
    "/private/etc/pam.d",
    # sshd_config and sshd_config.d
    "/private/etc/ssh/sshd_config*",
    # sh and zsh startup files: profile and zprofile, zshrc and zshrc_Apple_Terminal
    "/private/etc/*profile",
    "/private/etc/zshrc*",
    "/private/etc/periodic",
  ]
  max_size = 10485760
}

resource "zentral_turbo_file_export" "crash_reports" {
  name        = "Crash, panic and disk check reports"
  description = "Use when apps crash, the Mac restarts unexpectedly, or the disk has errors. Collects the kernel panics first, then the fsck logs and all diagnostic reports."
  # Reference Mac: time < 1 s, size 15-28 MiB, compressed size 6.9 MiB
  patterns = [
    # Kernel panics first, so that a size limit does not drop them
    "/Library/Logs/DiagnosticReports/*.panic",
    # fsck logs: APFS, APFS errors and HFS
    "/private/var/log/fsck_*.log",
    # All diagnostic reports
    "/Library/Logs/DiagnosticReports",
  ]
  max_size = 209715200
}
