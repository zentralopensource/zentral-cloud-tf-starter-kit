# DEP (Automated Device Enrollment)
#
# Only made when var.dep_virtual_server_name is set: a tenant has a DEP virtual
# server only after the ABM/ASM token is uploaded.
#
# The provider cannot set the default enrollment of a DEP virtual server. After
# the first apply, set this enrollment as the default enrollment of the virtual
# server in Zentral, so that the new devices get it.

data "zentral_mdm_dep_virtual_server" "default" {
  count = var.dep_virtual_server_name != null ? 1 : 0
  name  = var.dep_virtual_server_name
}

data "zentral_realm" "dep" {
  count = var.dep_virtual_server_name != null && var.dep_realm_name != null ? 1 : 0
  name  = var.dep_realm_name
}

resource "zentral_mdm_dep_enrollment" "default" {
  count = length(data.zentral_mdm_dep_virtual_server.default)

  display_name = "Zentral Cloud"
  blueprint_id = zentral_mdm_blueprint.default.id

  push_certificate_id = data.zentral_mdm_push_certificate.zentral-cloud.id
  acme_issuer_id      = data.zentral_mdm_acme_issuer.zentral-cloud.id
  scep_issuer_id      = data.zentral_mdm_scep_issuer.zentral-cloud.id

  enrollment = {
    meta_business_unit_id = zentral_meta_business_unit.default.id
  }

  # Realm authentication, only with var.dep_realm_name.
  # Without it, the user creates the first account in Setup Assistant, and this account is admin.
  authentication = length(data.zentral_realm.dep) > 0 ? {
    realm_uuid                       = data.zentral_realm.dep[0].uuid
    use_for_setup_assistant_user     = true
    setup_assistant_user_is_admin    = true
    setup_assistant_username_pattern = "$REALM_USER.DEVICE_USERNAME"
  } : null

  profile = {
    virtual_server_id = data.zentral_mdm_dep_virtual_server.default[0].id
    name              = "Default"

    allow_pairing      = false
    auto_advance_setup = false
    # required for the realm authentication, and for the bootstrap package during Setup Assistant
    await_device_configured = true

    is_mandatory     = true
    is_mdm_removable = false
    is_multi_user    = false
    is_supervised    = true

    # macOS keys only, see https://github.com/apple/device-management/blob/release/other/skipkeys.yaml
    # Not skipped: Biometric (Touch ID), Keyboard and Location (time zone).
    skip_setup_items = [
      "Accessibility",
      "Appearance",
      "AppleID",
      "AppStore",
      "Diagnostics",
      "EnableLockdownMode",
      "FileVault",
      "iCloudDiagnostics",
      "iCloudStorage",
      "Intelligence",
      "LiquidGlass",
      "Passcode",
      "Payment",
      "Privacy",
      "Restore",
      "ScreenTime",
      "Siri",
      "SoftwareUpdate",
      "TapToSetup",
      "TermsOfAddress",
      "TOS",
      "UpdateCompleted",
      "Welcome",
    ]
  }

  # The latest macOS 27 is required to enroll (28 is excluded).
  os_version_enforcement = {
    auto_macos_min_version_until = "28"
  }
}
