# Saved queries to run on demand, to troubleshoot the machines.

resource "zentral_osquery_query" "all-chrome-extensions" {
  name        = "All users Chrome extensions"
  description = "List all the Chrome extensions for all users"
  sql = trimspace(<<-EOT
  SELECT u.username, u.uid, e.*
  FROM users u
  JOIN chrome_extensions e ON (u.uid = e.uid)
  ORDER BY u.username, e.name;
  EOT
  )
}

resource "zentral_osquery_query" "all-homebrew-packages" {
  name        = "All homebrew packages"
  description = "List all the homebrew packages"
  sql         = "SELECT * FROM homebrew_packages;"
  platforms   = ["darwin"]
}

resource "zentral_osquery_query" "osquery-schedule" {
  name        = "Osquery schedule"
  description = "List all the scheduled queries"
  sql         = "SELECT * FROM osquery_schedule;"
}

resource "zentral_osquery_query" "osquery-extensions" {
  name        = "Osquery extensions"
  description = "List the extensions that osqueryd has loaded"
  sql         = "SELECT name, version, path FROM osquery_extensions;"
}

resource "zentral_osquery_query" "macadmins-mdm" {
  name        = "MDM enrollment (macadmins extension)"
  description = "Show the MDM enrollment of the device. Runs only where the macadmins osquery extension is loaded: on the other machines, osquery returns a 'no such table: mdm' error."
  sql         = "SELECT * FROM mdm;"
  platforms   = ["darwin"]
}

resource "zentral_osquery_query" "macadmins-munki-info" {
  name        = "Munki last run (macadmins extension)"
  description = "Show the information from the last Munki run. Runs only where the macadmins osquery extension is loaded: on the other machines, osquery returns a 'no such table: munki_info' error."
  sql         = "SELECT * FROM munki_info;"
  platforms   = ["darwin"]
}
