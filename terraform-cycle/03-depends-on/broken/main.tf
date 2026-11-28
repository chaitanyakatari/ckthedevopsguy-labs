resource "terraform_data" "db_migration" {
  input = "schema-v42"

  provisioner "local-exec" {
    command = "echo migrating to schema-v42"
  }

  depends_on = [local_file.app_config]
}

resource "local_file" "app_config" {
  filename = "${path.module}/out/app.env"
  content  = "SCHEMA=${terraform_data.db_migration.output}\n"
}
