# Push certificate and certificate issuers, shared by the OTA and DEP enrollments.
# Every Zentral Cloud tenant has them.

data "zentral_mdm_push_certificate" "zentral-cloud" {
  name = "Zentral Cloud"
}

data "zentral_mdm_acme_issuer" "zentral-cloud" {
  name = "Zentral Cloud"
}

data "zentral_mdm_scep_issuer" "zentral-cloud" {
  name = "Zentral Cloud"
}
