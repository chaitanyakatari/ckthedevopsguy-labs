# Terraform "Invalid for_each argument" / "Invalid count argument": 9 causes, reproduced and fixed live

🎬 Watch the video: https://youtu.be/Bv4gVysU9J8

Every error in the video is real output from **Terraform v1.17.2** with two free providers, **hashicorp/random** and
**hashicorp/local**, plus Terraform's built-in `terraform_data`. No backend (local state in each folder), no cloud
account, no Docker.

At plan time, Terraform has to decide how many instances of a resource exist (`count`) and what each one is called
(the `for_each` keys). Causes 1 to 7: that number or those keys come from something that only exists after apply.
Cause 8: the value is known, but the wrong kind. Cause 9: a function that only gets its value during apply.

## What you need
Terraform 1.11 or newer (the configs say `required_version = ">= 1.11"`), and internet access for the first
`terraform init`: it downloads `random` and `local` from the public Terraform Registry (in the video they came from a
local copy of the same providers, random 3.9.1 and local 2.9.1). With the plugin cache below, each provider is
downloaded only once for all 21 folders.

## Layout
- `orders/`: the healthy config (one `random_pet` per queue, `for_each = random_pet.queue`, `count = var.worker_count`)
- `0N-<cause>/broken` and `0N-<cause>/fixed`: one root module per cause. Every folder starts with no state, like a
  brand-new environment
- `modules/queues/`: the module cause 5 uses. Cause 6 has its own `modules/alerts/` inside `broken/` and `fixed/`
- `08-wrong-kind/` has two pairs: `types/` and `values/`

## Start
From the `terraform-invalidforeach` folder, initialise every folder once (the plugin cache downloads each provider
only once):
```bash
export TF_PLUGIN_CACHE_DIR="$HOME/.terraform.d/plugin-cache"
mkdir -p "$TF_PLUGIN_CACHE_DIR"
for d in $(find . -name versions.tf -exec dirname {} \; | sort); do
  (cd "$d" && terraform init -input=false > /dev/null) && echo "$d ok"
done
```
The healthy config plans clean:
```bash
cd orders
terraform plan | grep -E "will be|Plan:"
```
Two pets, `consumer["orders"]`, `consumer["payments"]`, `worker[0]` to `worker[2]`: `Plan: 7 to add, 0 to change, 0 to destroy.`
And `terraform plan | grep -A4 'consumer\["orders"\]'` shows `input = (known after apply)`: a value may wait for
apply, the key is already known.

## Break, read, fix
For each of the 9 causes, from its folder:
```bash
cd broken
terraform plan
diff main.tf ../fixed/main.tf
cd ../fixed
terraform plan | grep -E "will be|Plan:"
```
Every broken plan exits 1. Causes 1 to 7 print a partial plan first ("Terraform planned the following actions, but
then encountered a problem"), then the error box.

| # | Cause | Folder | What you'll see | Fix | Fixed plan |
|---|---|---|---|---|---|
| 1 | `count` from a resource attribute | `01-count-from-attribute` | `Error: Invalid count argument` on line 7, `count = random_integer.shards.result`: `The "count" value depends on resource attributes that cannot be determined until apply, so Terraform cannot predict how many instances will be created.` | `count = var.shards` (a variable, default 3). A variable or a literal, or a local built only from them, is known at plan time | `Plan: 3 to add` |
| 2 | A condition on an unknown value | `02-count-from-condition` | `Error: Invalid count argument` on line 6, `count = random_pet.queue.id != "" ? 1 : 0`: the ID doesn't exist yet, so Terraform can't tell if it's empty | A flag: `count = var.enable_alarm ? 1 : 0` (bool, default true). The ID is still used inside, as a value | `Plan: 2 to add` |
| 3 | `for_each` over unknown IDs | `03-set-of-unknowns` | `Error: Invalid for_each argument`, `for_each = toset([for q in random_pet.queue : q.id])`: `The "for_each" set includes values derived from resource attributes that cannot be determined until apply`. In a set, the values are the keys | `for_each = random_pet.queue` (a map keyed `orders` and `payments`), `input = each.value.id` | `Plan: 4 to add` |
| 4 | A map keyed by computed IDs | `04-computed-map-keys` | `Error: Invalid for_each argument`, `{ for name, q in random_pet.queue : q.id => name }`: `The "for_each" map includes keys derived from resource attributes` | Flip the map: `name => q.id`, `input = each.value` | `Plan: 4 to add` |
| 5 | `for_each` over a module output | `05-module-output` | `Error: Invalid for_each argument`, `for_each = toset(module.queues.ids)`, `module.queues.ids is tuple with 2 elements`. `grep -A2 output ../../modules/queues/main.tf` shows the two outputs | `for_each = module.queues.ids_by_name` (a map keyed by queue name), `input = each.value` | `Plan: 4 to add` |
| 6 | An unknown module input | `06-module-input` | `Error: Invalid count argument` `on modules/alerts/main.tf line 7`, `count = var.queue_id == null ? 0 : 1`. The cause is the caller: `grep -A3 'module "alerts"' main.tf` shows `queue_id = random_pet.queue.id` | `diff modules/alerts/main.tf ../fixed/modules/alerts/main.tf`: the module takes `enabled` (bool, default false), `count = var.enabled ? 1 : 0`. Then `diff main.tf ../fixed/main.tf`: the caller sets `enabled = true` | `Plan: 2 to add` |
| 7 | A data source read during apply | `07-data-source` | `Error: Invalid count argument` on line 16, a count from the content of `data.local_file.hosts`, which reads the file `local_file.hosts` in the same config writes. Steps below | `count = length(var.hosts)`, no data source | `Plan: 4 to add` with 3 hosts |
| 8 | Known, but the wrong kind | `08-wrong-kind/types`, `08-wrong-kind/values` | Four errors in each folder, no unknown value. Steps below | `toset()`, `toset(nonsensitive(keys(...)))`, no ephemeral keys or counts, defaults of `[]` and `0`, `max(0, ...)`, `floor()` | `Plan: 8 to add` (types), `Plan: 1 to add` (values) |
| 9 | A function that runs at apply | `09-apply-time-function` | `Error: Invalid for_each argument` (line 7, `uuid()` in the keys) and `Error: Invalid count argument` (line 11, `timestamp()`), and both blame "resource attributes" with no other resource in the config | A `random_uuid` per queue, keyed by queue name, with the UUID in the value, and `plantimestamp()` for the count | `Plan: 4 to add` (5 when you plan on the 1st of a month: the monthly report) |

### Cause 7, step by step
```bash
cd 07-data-source/broken
terraform plan
terraform plan 2>/dev/null | grep -A1 "read during apply"
```
`data.local_file.hosts will be read during apply` `(depends on a resource or a module with changes pending)`. The
error suggests `-target`. It works once:
```bash
terraform apply -target=local_file.hosts -auto-approve > apply.txt
grep -E "Warning|routine|Apply complete" apply.txt
terraform plan | grep -E "will be|Plan:"
```
Two warnings (`Resource targeting is in effect`, `Applied changes may be incomplete`), "not for routine use", `1 added`,
then `Plan: 2 to add` (health check 0 and 1). Now add a third host:
```bash
export TF_VAR_hosts='["orders-1","orders-2","orders-3"]'
terraform plan 2>&1 | grep -E "must be|Error:"
```
`local_file.hosts must be replaced`, and `Error: Invalid count argument` is back. The real fix:
```bash
diff main.tf ../fixed/main.tf
cd ../fixed
terraform plan | grep -E "will be|Plan:"
unset TF_VAR_hosts
```
`Plan: 4 to add`: the hosts file and health check 0, 1 and 2.

### Cause 8, step by step
```bash
cd 08-wrong-kind/types/broken
grep -E "variable|type|sensitive|ephemeral" variables.tf
terraform plan 2>&1 | grep -E "Error:|var\.|exposed|persist"
diff main.tf ../fixed/main.tf
diff variables.tf ../fixed/variables.tf
cd ../fixed
terraform plan | grep -E "will be|Plan:"
```
`var.queues is a list of string` (for_each wants a map, or set of strings), `var.queue_tokens has a sensitive value`
(`the sensitive value could be exposed as a resource instance key`), `var.queue_passwords has an ephemeral value` and
an ephemeral `count = var.shards` (`Terraform cannot persist it between plan/apply rounds`). Fixed: `Plan: 8 to add`.
```bash
cd ../../values/broken
grep -E "variable|default" variables.tf
terraform plan 2>&1 | grep -E "Error:|var\.|null|must|zero|number"
diff main.tf ../fixed/main.tf
diff variables.tf ../fixed/variables.tf
cd ../fixed
terraform plan | grep -E "will be|Plan:"
```
A null `for_each` (`A map, or set of strings is allowed.`), a null `count` (`An integer is required.`),
`count = var.workers - var.reserved` = 3 - 4 (`must be greater than or equal to zero.`) and `count = var.workers / 2`
= 1.5 (`value must be a whole number`). Fixed: only `pair[0]`, `Plan: 1 to add`: an empty set and a count of 0 plan fine.

## In production
- The Terraform docs: `count` can't refer to resource attributes that are only known after a configuration is
  applied, and the keys of a `for_each` map, or all values in a set of strings, must be known.
- `-target` is in the error message, but Terraform's own warning says it is not for routine use. In cause 7 it worked
  once, and the next change brought the error back.
- HCP Terraform Stacks can defer changes whose values aren't known yet, and finish them over several plan and apply
  rounds. Not shown in the video.

## Clean up
From the `terraform-invalidforeach` folder:
```bash
unset TF_VAR_hosts
find . \( -name .terraform -o -name out \) -type d -prune -exec rm -rf {} +
find . \( -name .terraform.lock.hcl -o -name 'terraform.tfstate*' -o -name apply.txt \) -type f -delete
```

Need help with Terraform, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
