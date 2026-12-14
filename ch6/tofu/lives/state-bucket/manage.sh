#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: %s {apply|destroy} {development|staging|production}\n' "${0##*/}" >&2
  exit 2
}

[[ $# -eq 2 ]] || usage

action=$1
environment=$2

case "$action" in
  apply|destroy) ;;
  *) usage ;;
esac

case "$environment" in
  development|staging|production) ;;
  *) usage ;;
esac

module_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
var_file="$module_dir/../$environment.tfvars"
export TF_DATA_DIR="$module_dir/.terraform/$environment"
export TF_WORKSPACE=default

tofu -chdir="$module_dir" init -input=false -reconfigure -var-file="$var_file" -var="environment=$environment"
exec tofu -chdir="$module_dir" "$action" -var-file="$var_file" -var="environment=$environment"
