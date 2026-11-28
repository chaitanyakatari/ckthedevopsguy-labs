# Terraform "Error: Cycle": 10 causes, reproduced and fixed live

🎬 Watch the video: https://youtu.be/ZVXJ-F-A3VQ

Every error in the video is real output from **Terraform v1.17.2**. Most causes use Terraform's built-in
`terraform_data`, a couple also use **hashicorp/local**. No backend (local state in each folder), no cloud account, no
Docker.

Causes 2 and 7 need real AWS resource types, so they use **hashicorp/aws**. There the AWS provider only runs `plan` and
`validate`, with fake keys, and never calls AWS. Those two stop at plan and validate: nothing is created.

Before Terraform changes anything, it builds a graph. Every reference is an arrow: this thing needs that thing first.
If the arrows go round in a circle, there is no first step. That's `Error: Cycle`, and the names under it are the loop.

## What you need
- Terraform 1.9 or newer (cause 9's cross-variable validation needs 1.9; tested on v1.17.2)
- Internet access for the first `terraform init`: it downloads `local` and `aws` from the public Terraform Registry
  (the video used local 2.9.1 and aws 6.74.0). The AWS provider is large, so use the plugin cache below: it is
  downloaded once for all five AWS folders.
- `jq` for cause 6

## Layout
- `orders/`: the healthy config: `terraform_data.db`, `terraform_data.app` (reads the db's host) and
  `local_file.app_config` (reads the app)
- `NN-<cause>/broken` and `NN-<cause>/fixed`: one root module per cause. Every folder starts with no state, like a
  brand-new environment
- `04-module-depends-on/modules/`: the two modules causes 4's `broken/` and `fixed/` share. Cause 5 has its own
  `modules/` inside `broken/` and `fixed/`
- `06-dependency-flip/` has `before/` and `after/` (cause 6 needs state, see its steps)
- `07-provider-config/fixed/` has two stacks: `bootstrap/` and `app/`

## Start
From the `terraform-cycle` folder. First, the environment for the AWS causes: fake keys, no `~/.aws` files, no
instance metadata. With these and the `skip_*` flags in their provider blocks, plan and validate run without an AWS
account:
```bash
export AWS_ACCESS_KEY_ID=lab AWS_SECRET_ACCESS_KEY=lab AWS_REGION=us-east-1
export AWS_CONFIG_FILE=/dev/null AWS_SHARED_CREDENTIALS_FILE=/dev/null AWS_EC2_METADATA_DISABLED=true
unset AWS_PROFILE
```
Then initialise every folder once (the plugin cache downloads each provider only once):
```bash
export TF_PLUGIN_CACHE_DIR="$HOME/.terraform.d/plugin-cache"
mkdir -p "$TF_PLUGIN_CACHE_DIR"
for d in $(find . -name main.tf -not -path '*/modules/*' -not -path './06-*' -exec dirname {} \; | sort); do
  (cd "$d" && terraform init -input=false > /dev/null) && echo "$d ok"
done
```
Every terminal you use for the AWS causes needs the three `export`/`unset` lines above.

The healthy config, what good looks like:
```bash
cd orders
grep -E 'resource|\.output' main.tf
terraform graph
terraform apply -auto-approve | grep complete
```
Arrows in one direction only: `"local_file.app_config" -> "terraform_data.app"` and
`"terraform_data.app" -> "terraform_data.db"`. The apply creates them in that order: database, app, config file.
`Apply complete! Resources: 3 added, 0 changed, 0 destroyed.`

## Break, read, fix
For causes 1 to 5 and 8 to 10, from the cause's folder:
```bash
cd broken
terraform plan
diff main.tf ../fixed/main.tf
cd ../fixed
terraform plan | grep -E "will be|Plan:"
```
Every broken plan exits 1 and creates nothing. `terraform validate` finds the same cycle. The order of the names in the
list can change between runs: read it as a loop, not top to bottom. Causes 8 and 9 have outputs only, so the `grep`
prints nothing for them: run a plain `terraform plan` in their `fixed/` folder, it shows `Changes to Outputs`. Causes 3
and 10 also apply, from `fixed/`: `terraform apply -auto-approve | grep complete`.

| # | Cause | Folder | What you'll see | Fix | Fixed |
|---|---|---|---|---|---|
| 1 | Two resources need each other | `01-two-resources` | `Error: Cycle:` `terraform_data.db`, `terraform_data.app`. The db's `allowed_from` reads the app's name, the app's `db_host` reads the db's host | The name is a plain string: `local.app_name`, read by both. Only one arrow is left: app needs db | `Plan: 2 to add` |
| 2 | Security groups that allow each other (AWS, plan only) | `02-security-groups` | `aws_security_group.db`, `aws_security_group.web`. Web's inline `egress` names db, db's inline `ingress` names web | No inline blocks. `fixed/rules.tf`: `aws_vpc_security_group_egress_rule.web_to_db` and `aws_vpc_security_group_ingress_rule.db_from_web`. A rule needs both groups, no group needs a rule | `Plan: 4 to add` (2 groups, 2 rules) |
| 3 | `depends_on` pointing the wrong way | `03-depends-on` | `local_file.app_config`, `terraform_data.db_migration`. The config reads the migration's output, `depends_on` says migrate after the config | Delete the `depends_on`: the reference already sets the order | `Plan: 2 to add`. Apply: migration first, then the config file, `2 added` |
| 4 | `depends_on` on a module | `04-module-depends-on` | Five names: `module.app (expand)`, `module.network (close)`, `module.network.terraform_data.firewall`, `module.network.var.app_port (expand)`, `module.app.output.port (expand)` | Remove `depends_on = [module.network]`. It means "wait for everything in network", including the firewall, which waits for app's port | `Plan: 3 to add` |
| 5 | Modules that feed each other | `05-module-loop` | Six names across both modules. `grep -E 'firewall\|port' main.tf modules/*/main.tf` shows the loop: app_port, the port output, the server, the firewall ID | A root `local.app_port = 8080`, passed into both modules; the app module takes `var.port`, its output is gone. Also `diff modules/app/main.tf ../fixed/modules/app/main.tf` | `Plan: 3 to add` |
| 6 | A flipped dependency + a replacement | `06-dependency-flip` | Steps below | Apply the new arrow first, then replace | `2 added, 0 changed, 2 destroyed` |
| 7 | A provider that needs its own resource (AWS, plan and validate only) | `07-provider-config` | Steps below | Two stacks | `Success! The configuration is valid.` |
| 8 | Locals that read each other | `08-locals` | `local.name (expand)`, `local.common_tags (expand)` | `name` reads `local.base_tags["env"]`, not `common_tags` | `Name = "orders-prod"`, `env = "prod"`, `team = "orders"` |
| 9 | Validations that check each other | `09-variable-validation` | `var.max_replicas (validation)`, `var.min_replicas (validation)`. `grep condition main.tf` shows the same rule twice | One check is enough: keep it on `max_replicas` | `replicas = "2-6"`. `terraform plan -var min_replicas=8` still fails: `max_replicas must not be less than min_replicas.` |
| 10 | `replace_triggered_by` pointing back | `10-replace-triggered-by` | `terraform_data.app`, `terraform_data.app_config`. The app's trigger points at `app_config`, `app_config` reads the app's output | Both read `local.app_version`. The trigger stays | `Plan: 2 to add`. Apply: config first, then the app, `2 added`. Then `terraform apply -auto-approve -replace=terraform_data.app_config \| grep complete`: the app is replaced too, `2 added, 0 changed, 2 destroyed` |

### Cause 1: draw the loop
For a loop between resources, Terraform can draw it. From `01-two-resources/broken`:
```bash
terraform graph -type=plan -draw-cycles | grep red | sed 's/\[root\] //g; s/ \[.*//'
```
Two red arrows: `"terraform_data.app (expand)" -> "terraform_data.db (expand)"` and back. Causes 2, 3 and 10 show two red
arrows too. For the module, locals, validation and destroy loops (4, 5, 6, 8, 9) it prints no red lines at all: read the
names in the error.

### Cause 6, step by step
This one needs state. Deploy release 1 with the `before/` config, then copy in the `after/` config, where the
dependency is flipped (before: app reads dns; after: dns reads app):
```bash
cd 06-dependency-flip
mkdir work
cp before/main.tf work/main.tf
cd work
terraform init -input=false > /dev/null
terraform apply -auto-approve > /dev/null
cp ../after/main.tf main.tf
```
Now plan release 2 (the flipped dependency and a replacement in the same run):
```bash
terraform plan -var release=2 2>&1 | grep -A7 Plan:
diff ../before/main.tf main.tf
terraform state pull | jq -c '.resources[] | [.name, .instances[0].dependencies]'
```
`Plan: 2 to add, 0 to change, 2 to destroy.`, then `Error: Cycle:` with `terraform_data.app (destroy)` and
`terraform_data.dns (destroy)`. The state still has the old arrow: `["app",["terraform_data.dns"]]`. Old objects are
deleted in the order the state says, the config says the opposite, and both are replaced in this run. The fix: split
the change.
```bash
terraform apply -auto-approve | grep complete
terraform state pull | jq -c '.resources[] | [.name, .instances[0].dependencies]'
terraform apply -auto-approve -var release=2 | grep complete
```
First `0 added, 2 changed, 0 destroyed` and the state now says `["dns",["terraform_data.app"]]`. Then release 2: old
dns destroyed, old app destroyed, new app, new dns, `2 added, 0 changed, 2 destroyed`.

### Cause 7, step by step
Needs the AWS `export`/`unset` lines from Start.
```bash
cd 07-provider-config/broken
terraform validate
grep -A2 assume_role main.tf
diff main.tf ../fixed/app/main.tf
diff iam.tf ../fixed/bootstrap/main.tf
```
`Error: Cycle:` `aws_iam_role.deployer` and `provider["registry.terraform.io/hashicorp/aws"]`: `role_arn =
aws_iam_role.deployer.arn`, a role this same provider creates. The fix: a `bootstrap` stack creates the role and outputs
`deployer_role_arn`, and the `app` stack takes it as `var.deployer_role_arn`.
```bash
cd ../fixed/bootstrap
terraform plan | grep -E "will be|Plan:"
cd ../app
terraform validate
```
`Plan: 1 to add` (the role), then `Success! The configuration is valid.` With a real account you would apply
`bootstrap` first, then pass its output to the app stack with `-var deployer_role_arn=...`. Here it stops at plan and
validate.

## In production
- AWS provider issue 11344: replacing an API Gateway deployment with `create_before_destroy` and `depends_on` on its API
  Gateway resources. Its cycle is full of `(destroy)` entries, like cause 6. Not shown in the video.
- The Terraform docs: use `depends_on` only as a last resort, and let references set the order. Provider arguments can
  only use values known before apply.
- The AWS provider docs recommend separate security group rule resources over inline rules, and warn against mixing
  both styles on one group.

## Clean up
From the `terraform-cycle` folder:
```bash
rm -rf 06-dependency-flip/work
find . \( -name .terraform -o -name out \) -type d -prune -exec rm -rf {} +
find . \( -name .terraform.lock.hcl -o -name 'terraform.tfstate*' \) -type f -delete
```

Need help with Terraform, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
