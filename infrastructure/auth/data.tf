data "terraform_remote_state" "k3s" {
  backend = "gcs"
  config = {
    bucket = "kshlab-tfstate"
    prefix = "homelab/k3s"
  }
}