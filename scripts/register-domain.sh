#!/bin/bash
# Registers this domain with Tesla's Fleet API (North America). Run it once, after the site is live.
# Asks for the client ID and secret, and never saves or prints them.
set -euo pipefail

DOMAIN="totalsafetysol.github.io"
API="https://fleet-api.prd.na.vn.cloud.tesla.com"
AUTH="https://fleet-auth.prd.vn.cloud.tesla.com/oauth2/v3/token"
KEY_URL="https://$DOMAIN/.well-known/appspecific/com.tesla.3p.public-key.pem"

if ! curl -fsS "$KEY_URL" | grep -q "BEGIN PUBLIC KEY"; then
  echo "The public key isn't live yet at $KEY_URL" >&2
  exit 1
fi

read -r -p "Tesla client ID: " CLIENT_ID
read -r -s -p "Tesla client secret (hidden): " CLIENT_SECRET
echo

# The secret and token go in through stdin so they don't show up in the process list.
RESPONSE=$(printf '%s' "$CLIENT_SECRET" | curl -sS "$AUTH" \
  --data-urlencode "grant_type=client_credentials" \
  --data-urlencode "client_id=$CLIENT_ID" \
  --data-urlencode "client_secret@-" \
  --data-urlencode "scope=openid vehicle_device_data vehicle_location vehicle_cmds vehicle_charging_cmds" \
  --data-urlencode "audience=$API")
unset CLIENT_SECRET

TOKEN=$(printf '%s' "$RESPONSE" | plutil -extract access_token raw -o - - 2>/dev/null) || {
  echo "Tesla didn't issue a token. It said: $RESPONSE" >&2
  exit 1
}

echo "Registering $DOMAIN..."
printf 'Authorization: Bearer %s\n' "$TOKEN" | curl -sS --fail-with-body "$API/api/1/partner_accounts" \
  -H @- -H "Content-Type: application/json" \
  -d "{\"domain\":\"$DOMAIN\"}" || { echo; echo "Registration failed." >&2; exit 1; }

echo
echo "Registered. Next, open https://tesla.com/_ak/$DOMAIN on the phone with your Tesla app."
