resource "zentral_osquery_pack" "compliance-checks" {
  name        = "Compliance checks"
  description = "The compliance checks for the standard macOS client"
}

resource "zentral_osquery_query" "santa-sysext-cc" {
  name        = "Santa system extension check"
  description = "Check if the Santa system extension is activated, running and up-to-date"
  sql = trimspace(<<-EOT
  WITH expected_sysexts(team, identifier, min_version) AS (
    VALUES ('ZMCG7MLDV9', 'com.northpolesec.santa.daemon', '2026.10')
  ), found_sysexts AS (
    SELECT expected_sysexts.*, system_extensions.version, system_extensions.state,
    CASE
      WHEN version_compare(coalesce(system_extensions.version, '0'), expected_sysexts.min_version) >= 0
        AND system_extensions.state == 'activated_enabled'
      THEN 'OK'
      ELSE 'FAILED'
    END individual_ztl_status
    FROM expected_sysexts
    LEFT JOIN system_extensions ON (
      system_extensions.team = expected_sysexts.team
      AND system_extensions.identifier = expected_sysexts.identifier
    )
  ) SELECT team, identifier, version, state, MAX(individual_ztl_status) OVER () ztl_status
  FROM found_sysexts
  EOT
  )
  platforms                = ["darwin"]
  compliance_check_enabled = true
  scheduling = {
    pack_id             = zentral_osquery_pack.compliance-checks.id,
    interval            = var.osquery_default_compliance_check_interval,
    log_removed_actions = false,
    snapshot_mode       = true
  }
}

resource "zentral_osquery_query" "turbo-sysext-cc" {
  name        = "Turbo system extension check"
  description = "Check if the Turbo Endpoint Security system extension is activated, running and up-to-date"
  sql = trimspace(<<-EOT
  WITH expected_sysexts(team, identifier, min_version) AS (
    VALUES ('WQ28ZDJ49Y', 'com.zentral.turbo.security', '0.32.1')
  ), found_sysexts AS (
    SELECT expected_sysexts.*, system_extensions.version, system_extensions.state,
    CASE
      WHEN version_compare(coalesce(system_extensions.version, '0'), expected_sysexts.min_version) >= 0
        AND system_extensions.state == 'activated_enabled'
      THEN 'OK'
      ELSE 'FAILED'
    END individual_ztl_status
    FROM expected_sysexts
    LEFT JOIN system_extensions ON (
      system_extensions.team = expected_sysexts.team
      AND system_extensions.identifier = expected_sysexts.identifier
    )
  ) SELECT team, identifier, version, state, MAX(individual_ztl_status) OVER () ztl_status
  FROM found_sysexts
  EOT
  )
  platforms                = ["darwin"]
  compliance_check_enabled = true
  scheduling = {
    pack_id             = zentral_osquery_pack.compliance-checks.id,
    interval            = var.osquery_default_compliance_check_interval,
    log_removed_actions = false,
    snapshot_mode       = true
  }
}

resource "zentral_osquery_query" "sip-cc" {
  name        = "SIP compliance check"
  description = "Check if System Integrity Protection (SIP) is enabled"
  sql = trimspace(<<-EOT
  with expected_config_flags(config_flag, enabled) as (
    values ('sip', 1),
           ('allow_any_recovery_os', 0),
           ('allow_apple_internal', 0),
           ('allow_device_configuration', 0),
           ('allow_executable_policy_override', 0),
           ('allow_kernel_debugger', 0),
           ('allow_task_for_pid', 0),
           ('allow_unapproved_kexts', 0),
           ('allow_unauthenticated_root', 0),
           ('allow_unrestricted_dtrace', 0),
           ('allow_unrestricted_fs', 0),
           ('allow_unrestricted_nvram', 0),
           ('allow_untrusted_kexts', 0)
  ) select ef.config_flag, ef.enabled expected, sc.enabled, sc.enabled_nvram,
  case when sc.config_flag is NULL or (sc.enabled = ef.enabled and sc.enabled_nvram = ef.enabled)
  then 'OK' else 'FAILED' end ztl_status
  from expected_config_flags ef
  left join sip_config sc on (sc.config_flag = ef.config_flag)
  EOT
  )
  platforms                = ["darwin"]
  compliance_check_enabled = true
  scheduling = {
    pack_id             = zentral_osquery_pack.compliance-checks.id,
    interval            = var.osquery_default_compliance_check_interval,
    log_removed_actions = false,
    snapshot_mode       = true
  }
}

resource "zentral_osquery_query" "filevault-status" {
  name        = "FileVault status"
  description = "Check if FileVault is on"
  sql = trimspace(<<-EOT
  select m.path, de.filevault_status,
  case when de.filevault_status = 'on' then 'OK' else 'FAILED' end ztl_status
  from mounts m
  join disk_encryption de on (m.device = de.name)
  where de.uid <> '';
  EOT
  )
  platforms                = ["darwin"]
  compliance_check_enabled = true
  scheduling = {
    pack_id             = zentral_osquery_pack.compliance-checks.id,
    interval            = var.osquery_default_compliance_check_interval,
    log_removed_actions = false,
    snapshot_mode       = true
  }
}
