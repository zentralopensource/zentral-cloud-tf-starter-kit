# Zentral Cloud TF Starter Kit

The Terraform/OpenTofu terraform configuration used to pre-configure the tenants in Zentral Cloud.

It sets up a default macOS client with MDM, Monolith/Munki, Osquery, Santa and Turbo.

## Requirements

- Zentral provider `0.1.88` or later.
- macOS 26 or later on the clients. The bootstrap package requires macOS 26, and the
  software update enforcements cover macOS 26 and macOS 27.
- In the "Zentral Cloud" Monolith repository, the production catalog must have the
  `munkitools`, `osquery`, `macadmins_extension`, `santa` and `Turbo` packages.

## Variables

| Variable | Required | Description |
|---|---|---|
| `fqdn` | yes | FQDN of the Zentral tenant |
| `api_token` | yes | Zentral API token |
| `dep_virtual_server_name` | no | Name of the DEP virtual server. Leave unset for no DEP enrollment. |
| `dep_realm_name` | no | Name of the realm used to authenticate the users in Setup Assistant. Leave unset for no authentication. |
| `osquery_default_compliance_check_interval` | no | Osquery compliance check interval in seconds, `3600` by default |

## DEP enrollment

A tenant has a DEP virtual server only after the ABM/ASM token is uploaded. Set
`dep_virtual_server_name` to the name of this virtual server to make the DEP
enrollment. Set `dep_realm_name` too, to authenticate the users in Setup
Assistant and use their realm details for the first account.

The provider cannot set the default enrollment of a DEP virtual server. After the
first apply, set the "Zentral Cloud" DEP enrollment as the default enrollment of
the virtual server in Zentral, so that the new devices get it.

## Turbo

Turbo enrolls Munki: its settings profile has the Munki enrollment secret, and
the Default Monolith manifest has no Munki enrollment package.

The sysdiagnose, file exports and OS logs in `turbo_collected_files.tf` and
`turbo_os_logs.tf` are recipes. To collect one from a machine, schedule it with
the "Schedule one-time job" action on the page of the machine in Zentral.
