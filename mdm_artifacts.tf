# Monolith

resource "zentral_mdm_artifact" "monolith-default-enrollment" {
  name      = "Monolith - Default enrollment"
  type      = "Profile"
  channel   = "Device"
  platforms = ["macOS"]
}

resource "zentral_mdm_profile" "monolith-default-enrollment-1" {
  artifact_id = zentral_mdm_artifact.monolith-default-enrollment.id
  source = base64encode(
    templatefile(
      "${path.module}/mobileconfigs/monolith.default-enrollment.v1.mobileconfig",
      {
        fqdn   = var.fqdn,
        secret = zentral_monolith_enrollment.default.secret
      }
    )
  )
  macos   = true
  version = 1
}

resource "zentral_mdm_artifact" "managedsoftwareupdate-tcc" {
  name      = "managedsoftwareupdate - TCC"
  type      = "Profile"
  channel   = "Device"
  platforms = ["macOS"]
}

resource "zentral_mdm_profile" "managedsoftwareupdate-tcc-1" {
  artifact_id = zentral_mdm_artifact.managedsoftwareupdate-tcc.id
  source      = filebase64("${path.module}/mobileconfigs/managedsoftwareupdate.tcc.v1.mobileconfig")
  macos       = true
  version     = 1
}

# Bootstrap package

# During Setup Assistant, the artifacts that the bootstrap package requires are
# installed before it, so that the agents start with their profiles in place.

resource "zentral_mdm_artifact" "bootstrap-pkg" {
  name                           = "Monolith - Bootstrap package"
  type                           = "Enterprise App"
  channel                        = "Device"
  platforms                      = ["macOS"]
  auto_update                    = false
  install_during_setup_assistant = true
  requires = [
    zentral_mdm_artifact.monolith-default-enrollment.id,
    zentral_mdm_artifact.turbo-settings.id,
    zentral_mdm_artifact.turbo-tcc.id,
    zentral_mdm_artifact.turbo-system-extension-policy.id,
  ]
}

resource "zentral_mdm_enterprise_app" "bootstrap-pkg-2024-001" {
  artifact_id       = zentral_mdm_artifact.bootstrap-pkg.id
  package_uri       = "s3://zentral-pro-services-artifacts-eu-central-1/saas-public/bootstrap-2026.009.pkg"
  package_sha256    = "21a449449fc89facab792682424b5d99c454f69d71a2b82bab62b7eb2947812e"
  macos             = true
  macos_min_version = 26
  version           = 1
}

# All

resource "zentral_mdm_artifact" "servicemanagement" {
  name      = "All - Managed Login Items settings"
  type      = "Profile"
  channel   = "Device"
  platforms = ["macOS"]
}

resource "zentral_mdm_profile" "servicemanagement-1" {
  artifact_id = zentral_mdm_artifact.servicemanagement.id
  source      = filebase64("${path.module}/mobileconfigs/all.servicemanagement.v1.mobileconfig")
  macos       = true
  version     = 2
}

# Google Santa

resource "zentral_mdm_artifact" "santa-tcc" {
  name      = "Santa - TCC"
  type      = "Profile"
  channel   = "Device"
  platforms = ["macOS"]
}

resource "zentral_mdm_profile" "santa-tcc-1" {
  artifact_id = zentral_mdm_artifact.santa-tcc.id
  source      = filebase64("${path.module}/mobileconfigs/santa.tcc.v1.mobileconfig")
  macos       = true
  version     = 1
}

resource "zentral_mdm_artifact" "santa-system-extension-policy" {
  name      = "Santa - System Extension policy"
  type      = "Profile"
  channel   = "Device"
  platforms = ["macOS"]
}

resource "zentral_mdm_profile" "santa-system-extension-policy-1" {
  artifact_id = zentral_mdm_artifact.santa-system-extension-policy.id
  source      = filebase64("${path.module}/mobileconfigs/santa.system-extension-policy.v1.mobileconfig")
  macos       = true
  version     = 1
}

resource "zentral_mdm_artifact" "santa-notificationsettings" {
  name      = "Santa - Notification settings"
  type      = "Profile"
  channel   = "Device"
  platforms = ["macOS"]
}

resource "zentral_mdm_profile" "santa-notificationsettings-1" {
  artifact_id = zentral_mdm_artifact.santa-notificationsettings.id
  source      = filebase64("${path.module}/mobileconfigs/santa.notificationsettings.v1.mobileconfig")
  macos       = true
  version     = 1
}

resource "zentral_mdm_artifact" "santa-default-configuration" {
  name      = "Santa - Default configuration"
  type      = "Profile"
  channel   = "Device"
  platforms = ["macOS"]
}

resource "zentral_mdm_profile" "santa-default-configuration-1" {
  artifact_id = zentral_mdm_artifact.santa-default-configuration.id
  source = base64encode(
    templatefile(
      "${path.module}/mobileconfigs/santa.default-configuration.v1.mobileconfig",
      {
        fqdn   = var.fqdn,
        secret = zentral_santa_enrollment.default.secret
      }
    )
  )
  macos   = true
  version = 1
}

# Osquery

resource "zentral_mdm_artifact" "osquery-tcc" {
  name      = "Osquery - TCC"
  type      = "Profile"
  channel   = "Device"
  platforms = ["macOS"]
}

resource "zentral_mdm_profile" "osquery-tcc-1" {
  artifact_id = zentral_mdm_artifact.osquery-tcc.id
  source      = filebase64("${path.module}/mobileconfigs/osquery.tcc.v1.mobileconfig")
  macos       = true
  version     = 1
}

resource "zentral_mdm_artifact" "system-logging" {
  name      = "system logging - enable private data"
  type      = "Profile"
  channel   = "Device"
  platforms = ["macOS"]
}

resource "zentral_mdm_profile" "system-logging-1" {
  artifact_id = zentral_mdm_artifact.system-logging.id
  source      = filebase64("${path.module}/mobileconfigs/system.logging.v1.mobileconfig")
  macos       = true
  version     = 1
}

# Turbo

resource "zentral_mdm_artifact" "turbo-settings" {
  name      = "Turbo - Settings"
  type      = "Profile"
  channel   = "Device"
  platforms = ["macOS"]
}

resource "zentral_mdm_profile" "turbo-settings-1" {
  artifact_id = zentral_mdm_artifact.turbo-settings.id
  source = base64encode(
    templatefile(
      "${path.module}/mobileconfigs/turbo.settings.v1.mobileconfig",
      {
        fqdn                    = var.fqdn,
        munki_enrollment_secret = zentral_munki_enrollment.default.secret,
        turbo_enrollment_secret = zentral_turbo_enrollment.default.secret,
      }
    )
  )
  macos   = true
  version = 1
}

# Full Disk Access for the Turbo app, which runs the jobs,
# and for its Endpoint Security system extension.

resource "zentral_mdm_artifact" "turbo-tcc" {
  name      = "Turbo - TCC"
  type      = "Profile"
  channel   = "Device"
  platforms = ["macOS"]
}

resource "zentral_mdm_profile" "turbo-tcc-1" {
  artifact_id = zentral_mdm_artifact.turbo-tcc.id
  source      = filebase64("${path.module}/mobileconfigs/turbo.tcc.v1.mobileconfig")
  macos       = true
  version     = 1
}

resource "zentral_mdm_artifact" "turbo-system-extension-policy" {
  name      = "Turbo - System Extension policy"
  type      = "Profile"
  channel   = "Device"
  platforms = ["macOS"]
}

resource "zentral_mdm_profile" "turbo-system-extension-policy-1" {
  artifact_id = zentral_mdm_artifact.turbo-system-extension-policy.id
  source      = filebase64("${path.module}/mobileconfigs/turbo.system-extension-policy.v1.mobileconfig")
  macos       = true
  version     = 1
}
