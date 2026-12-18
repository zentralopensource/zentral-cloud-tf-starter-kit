# Turbo OS logs
#
# Recipes saved for later use. To collect one from a machine, schedule it
# with the "Schedule one-time job" action on the page of the machine in the
# Zentral console, or with a POST to the /api/turbo/one_time_jobs/ endpoint,
# with the job_id of the OS log.

# MDM: check-ins, commands, profiles and the XPC requests to mdmclient.
resource "zentral_turbo_os_log" "mdm_client" {
  name        = "MDM client"
  description = "mdmclient entries of the last day"

  predicate = trimspace(<<-EOT
    subsystem == "com.apple.ManagedClient" AND process == "mdmclient"
  EOT
  )
  last = "1d"

  # These entries compress well: 100 MiB of NDJSON is a few MB in the archive
  max_size = 104857600
}

# Software update enforcement: how softwareupdated reads the DDM declarations.
# A predicate on the process only, process == "softwareupdated", gives many
# times more entries.
resource "zentral_turbo_os_log" "software_update_ddm" {
  name        = "Software update DDM"
  description = "DDM entries of softwareupdated over the last week"

  predicate = trimspace(<<-EOT
    subsystem == "com.apple.SoftwareUpdateMacController" AND category == "DDM"
  EOT
  )
  last = "7d"
}

# Turbo monitoring

# Errors and faults of Turbo and of its Endpoint Security extension.
resource "zentral_turbo_os_log" "turbo_errors" {
  name        = "Turbo errors"
  description = "Use first when Turbo reports a problem. Collects the errors and faults of Turbo and of its Endpoint Security extension over the last 7 days."

  # Reference Mac: time 2 s, size 1.4 MiB, compressed size 0.06 MiB
  predicate = "subsystem == \"com.zentral.turbo\" AND (messageType == error OR messageType == fault)"
  last      = "7d"
  max_size  = 104857600
}

# All Turbo entries, with the system messages about Turbo; 7 days would be near the 480 s limit.
resource "zentral_turbo_os_log" "turbo_agent" {
  name        = "Turbo agent logs"
  description = "Use to examine Turbo and its Endpoint Security extension: job runs, enrollment, uploads, memory use, errors, and the launchd, system extension, TCC and background task messages about Turbo."

  # Reference Mac: time 104 s, size 3.6 MiB, compressed size 0.2 MiB
  predicate = "(subsystem == \"com.zentral.turbo\" AND process IN {\"turbod\", \"com.zentral.turbo.security\", \"Turbo\"}) OR (process IN {\"turbod\", \"com.zentral.turbo.security\"} AND (messageType == error OR messageType == fault)) OR (process IN {\"launchd\", \"sysextd\", \"endpointsecurityd\", \"tccd\", \"smd\", \"backgroundtaskmanagementd\"} AND eventMessage CONTAINS \"com.zentral.turbo\") OR (process IN {\"kernel\", \"ReportCrash\", \"osanalyticshelper\", \"spindump\"} AND eventMessage CONTAINS \"turbod\")"
  last      = "3d"
  level     = "info"
  max_size  = 104857600
}

# General-purpose

# Privacy permissions: the TCC access decisions.
resource "zentral_turbo_os_log" "privacy" {
  name        = "Privacy permission (TCC)"
  description = "Use when an app or agent cannot get access to files, the camera, the screen or other protected data. Collects the TCC access decisions of the last day."

  # Reference Mac: time 6-50 s, size 125 MiB, compressed size 4.1 MiB
  predicate = "subsystem == \"com.apple.TCC\" AND category == \"access\""
  last      = "1d"
}
