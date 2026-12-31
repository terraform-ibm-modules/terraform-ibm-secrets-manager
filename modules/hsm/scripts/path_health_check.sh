#!/bin/bash
##############################################################################
# HSM path health check.
#
# A built path stays in `provisioning` or `pending_approval` until the health
# check API is called. Every INTERVAL seconds, for up to TIMEOUT seconds, this script:
#   1. Calls the health check API of the path (POST .../health_check)
#   2. Reads the path (GET) and prints its provisioning and health state
#   3. Stops when the path is `completed` or is in a state that cannot complete
#
# Required env vars: IAM_TOKEN, REGION, INSTANCE_ID, DESTINATION_ID, PATH_ID,
# PATH_NAME, GATEWAY_CRN, TIMEOUT and INTERVAL.
# Optional env var: ENDPOINT_TYPE (`public` by default, or `private` to use the private endpoint).
# Needs bash, curl and awk.
#
# Exit codes: 0 completed, 1 cannot complete, 2 timed out.
##############################################################################

set -u

if [ "${ENDPOINT_TYPE:-public}" = "private" ]; then
  host="private.${REGION}.secrets-manager.cloud.ibm.com"
else
  host="${REGION}.secrets-manager.cloud.ibm.com"
fi
path_url="https://${host}/v2/instances/${INSTANCE_ID}/hsm_destinations/${DESTINATION_ID}/paths/${PATH_ID}"
auth="Bearer ${IAM_TOKEN#Bearer }" # pragma: allowlist secret
SECONDS=0
attempt=0

while true; do
  attempt=$((attempt + 1))
  curl -sS -m 60 -o /dev/null -X POST -H "Authorization: $auth" -H "Accept: application/json" "$path_url/health_check" || true
  body=$(curl -sS -m 60 -H "Authorization: $auth" -H "Accept: application/json" "$path_url" | tr -d '\n' || true)
  state=$(printf '%s' "$body" | sed -n 's/.*"provisioning_state"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
  health=$(printf '%s' "$body" | sed -n 's/.*"health_state"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
  echo "$PATH_NAME, attempt $attempt (${SECONDS}s): provisioning_state=$state health_state=$health"
  [ -n "$state" ] || echo "Unexpected response for $PATH_NAME: $body" >&2

  case "$state" in
    completed) exit 0 ;;
    vpe_provisioning_failed | crn_already_in_use | approval_declined | deleting | deletion_failed)
      echo "The path $PATH_NAME cannot complete from the state $state" >&2
      exit 1
      ;;
    pending_approval)
      echo ""
      echo "=========================================================================="
      echo " [MANUAL ACTION REQUIRED] Approve the VPE connection of the path $PATH_NAME"
      echo " 1. Open IBM Cloud Console -> VPC Infrastructure -> Private Path service gateways"
      echo " 2. Open gateway: $GATEWAY_CRN"
      echo " 3. Endpoint gateway connections -> Permit the pending connection"
      echo "=========================================================================="
      echo ""
      ;;
  esac

  [ "$SECONDS" -lt "$TIMEOUT" ] || break
  sleep "$INTERVAL"
done

echo "The path $PATH_NAME is not completed after ${SECONDS}s" >&2
exit 2
