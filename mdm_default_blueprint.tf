resource "zentral_mdm_blueprint" "default" {
  name                        = "Default"
  collect_apps                = "ALL"
  collect_certificates        = "ALL"
  collect_profiles            = "ALL"
  legacy_profiles_via_ddm     = true
  filevault_config_id         = zentral_mdm_filevault_config.default.id
  recovery_password_config_id = zentral_mdm_recovery_password_config.default.id
  software_update_enforcement_ids = [
    zentral_mdm_software_update_enforcement.macos-26.id,
    zentral_mdm_software_update_enforcement.macos-27.id,
  ]
}

# FileVault

resource "zentral_mdm_filevault_config" "default" {
  name                         = "Default"
  escrow_location_display_name = "Zentral Cloud"
  at_login_only                = true
  bypass_attempts              = 0
  destroy_key_on_standby       = true
  show_recovery_key            = false
  # rotate the PRK 60 minutes after it has been revealed
  prk_reveal_rotation_delay = 60
}

# Recovery password

resource "zentral_mdm_recovery_password_config" "default" {
  name = "Default"
  # rotate the recovery password 60 minutes after it has been revealed
  reveal_rotation_delay = 60
}

# Software update enforcements, one per major macOS version.
# Each Mac is kept on the latest version of its major version.

resource "zentral_mdm_software_update_enforcement" "macos-26" {
  name                  = "macOS 26"
  platforms             = ["macOS"]
  min_device_os_version = "26"
  max_device_os_version = "27"
  max_os_version        = "27"
  delay_days            = 7
  local_time            = "09:30:00"
  details_url           = "https://support.apple.com/en-us/122868"
}

resource "zentral_mdm_software_update_enforcement" "macos-27" {
  name                  = "macOS 27"
  platforms             = ["macOS"]
  min_device_os_version = "27"
  max_device_os_version = "28"
  max_os_version        = "28"
  delay_days            = 7
  local_time            = "09:30:00"
  details_url           = "https://support.apple.com/en-us/127257"
}

# Bootstrap package

resource "zentral_mdm_blueprint_artifact" "bootstrap-pkg" {
  blueprint_id = zentral_mdm_blueprint.default.id
  artifact_id  = zentral_mdm_artifact.bootstrap-pkg.id
  macos        = true
}

# All

resource "zentral_mdm_blueprint_artifact" "servicemanagement" {
  blueprint_id = zentral_mdm_blueprint.default.id
  artifact_id  = zentral_mdm_artifact.servicemanagement.id
  macos        = true
}

# Santa

resource "zentral_mdm_blueprint_artifact" "santa-tcc" {
  blueprint_id = zentral_mdm_blueprint.default.id
  artifact_id  = zentral_mdm_artifact.santa-tcc.id
  macos        = true
}

resource "zentral_mdm_blueprint_artifact" "santa-system-extension-policy" {
  blueprint_id = zentral_mdm_blueprint.default.id
  artifact_id  = zentral_mdm_artifact.santa-system-extension-policy.id
  macos        = true
}

resource "zentral_mdm_blueprint_artifact" "santa-notificationsettings" {
  blueprint_id = zentral_mdm_blueprint.default.id
  artifact_id  = zentral_mdm_artifact.santa-notificationsettings.id
  macos        = true
}

resource "zentral_mdm_blueprint_artifact" "santa-default-configuration" {
  blueprint_id = zentral_mdm_blueprint.default.id
  artifact_id  = zentral_mdm_artifact.santa-default-configuration.id
  macos        = true
}

# Monolith

resource "zentral_mdm_blueprint_artifact" "monolith-default-enrollment" {
  blueprint_id = zentral_mdm_blueprint.default.id
  artifact_id  = zentral_mdm_artifact.monolith-default-enrollment.id
  macos        = true
}

resource "zentral_mdm_blueprint_artifact" "managedsoftwareupdate-tcc" {
  blueprint_id = zentral_mdm_blueprint.default.id
  artifact_id  = zentral_mdm_artifact.managedsoftwareupdate-tcc.id
  macos        = true
}

# Osquery

resource "zentral_mdm_blueprint_artifact" "osquery-tcc" {
  blueprint_id = zentral_mdm_blueprint.default.id
  artifact_id  = zentral_mdm_artifact.osquery-tcc.id
  macos        = true
}

resource "zentral_mdm_blueprint_artifact" "system-logging" {
  blueprint_id = zentral_mdm_blueprint.default.id
  artifact_id  = zentral_mdm_artifact.system-logging.id
  macos        = true
}

# Turbo

resource "zentral_mdm_blueprint_artifact" "turbo-settings" {
  blueprint_id = zentral_mdm_blueprint.default.id
  artifact_id  = zentral_mdm_artifact.turbo-settings.id
  macos        = true
}

resource "zentral_mdm_blueprint_artifact" "turbo-tcc" {
  blueprint_id = zentral_mdm_blueprint.default.id
  artifact_id  = zentral_mdm_artifact.turbo-tcc.id
  macos        = true
}

resource "zentral_mdm_blueprint_artifact" "turbo-system-extension-policy" {
  blueprint_id = zentral_mdm_blueprint.default.id
  artifact_id  = zentral_mdm_artifact.turbo-system-extension-policy.id
  macos        = true
}
