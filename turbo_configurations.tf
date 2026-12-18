# Turbo configuration + enrollment
#
# The Turbo settings profile (mdm_artifacts.tf) gives the agent the Turbo
# enrollment secret, and the Munki enrollment secret: Turbo enrolls Munki.

resource "zentral_turbo_configuration" "default" {
  name               = "Default"
  inventory_interval = 14400
}

resource "zentral_turbo_enrollment" "default" {
  configuration_id      = zentral_turbo_configuration.default.id
  meta_business_unit_id = zentral_meta_business_unit.default.id
}
