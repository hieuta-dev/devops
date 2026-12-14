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

find_github_oidc_provider() {
  aws iam list-open-id-connect-providers \
    --query "OpenIDConnectProviderList[?ends_with(Arn, ':oidc-provider/token.actions.githubusercontent.com')].Arn | [0]" \
    --output text
}

module_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
var_file="$module_dir/../$environment.tfvars"
export TF_DATA_DIR="$module_dir/.terraform/$environment"
export TF_WORKSPACE=default

tofu -chdir="$module_dir" init -input=false -reconfigure -backend-config="path=$environment.tfstate"

if [[ "$action" == apply ]]; then
  provider_arn=$(find_github_oidc_provider)
  if [[ "$provider_arn" == None ]]; then
    if ! create_result=$(aws iam create-open-id-connect-provider \
      --url https://token.actions.githubusercontent.com \
      --client-id-list sts.amazonaws.com --output text 2>&1); then
      # Another apply may have created the shared provider after our lookup.
      provider_arn=$(find_github_oidc_provider)
      if [[ "$provider_arn" == None ]]; then
        printf '%s\n' "$create_result" >&2
        exit 1
      fi
    fi
  fi
fi

exec tofu -chdir="$module_dir" "$action" \
  -var-file="$var_file" -var="environment=$environment" -var="reuse_github_oidc_provider=true"
