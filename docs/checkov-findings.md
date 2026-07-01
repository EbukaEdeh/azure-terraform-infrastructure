# Checkov findings — what was fixed and what was accepted

Ran `checkov -d .` locally. Started at 19 passed / 10 failed. Fixed the four that were
free and had no architectural downside; the remaining six are documented here with
the reasoning, not silently suppressed.

## Fixed

- **CKV_AZURE_50** (VM extensions) — added `allow_extension_operations = false` on the
  VM. This VM has no legitimate need for arbitrary extension installs, so closing that
  door costs nothing.
- **CKV2_AZURE_40** (storage shared key auth) — added
  `shared_access_key_enabled = false`. Forces Azure AD/managed-identity auth instead of
  a long-lived account key; nothing in this stack uses key-based access.
- **CKV2_AZURE_41** (SAS expiration policy) — added a `sas_policy` block capping any
  issued SAS token's lifetime at 24 hours.
- **CKV2_AZURE_38** (soft delete) — added `blob_properties.delete_retention_policy`
  and `container_delete_retention_policy` (7 days). Protects against accidental
  deletes at negligible storage cost.

## Accepted, with reasoning

- **CKV_AZURE_206** (storage replication) — flags `LRS` and wants `ZRS`/`GRS`. `LRS`
  was a deliberate choice (see Project 1's README) to stay inside the free/cheapest
  tier for a solo portfolio demo. Real workload with a real budget: use `GRS` at
  minimum for anything customer-facing.
- **CKV_AZURE_119** (VM has a public IP) — the VM intentionally has a public IP so it's
  reachable for SSH directly from the admin's home IP without extra infrastructure. The
  NSG already restricts this to a single `/32` source. Production alternative: Azure
  Bastion or a VPN gateway, removing the public IP entirely — both cost more than this
  project's $0 budget allows for a demo.
- **CKV_AZURE_59** (storage public network access) — fully disabling public network
  access requires a private endpoint (and the VNet plumbing to reach it), which is real
  infrastructure this project doesn't otherwise need. Noted as a "with a real
  budget/team" item rather than half-implementing private networking for one storage
  account.
- **CKV_AZURE_33** (queue service logging) — this stack never creates or uses Azure
  Queue storage, so this check is checkov flagging a default property on a service this
  project doesn't touch. Low signal; would revisit if queues were ever added.
- **CKV2_AZURE_33** (private endpoint) — same reasoning as CKV_AZURE_59: needs a
  private endpoint + VNet integration this project doesn't otherwise require.
- **CKV2_AZURE_1** (customer-managed key encryption) — requires standing up an Azure
  Key Vault and wiring a CMK, which is a real, ongoing operational responsibility (key
  rotation, access policy) not justified for a single portfolio storage account using
  Microsoft-managed keys (still encrypted at rest by default).

**What I'd do differently with a real budget/team:** GRS replication, Azure Bastion
instead of a public VM IP, a private endpoint in front of the storage account, and
customer-managed key encryption via Key Vault — in roughly that priority order.
