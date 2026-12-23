#!/bin/bash
source /home/steam/server/functions.sh

cd "$SERVER_DIR" || exit 1

export LD_LIBRARY_PATH=".:bin:${LD_LIBRARY_PATH}"

args=(
  -game garrysmod
  -ip 0.0.0.0
  -port "${PORT:-27015}"
  -strictportbind
  +maxplayers "${MAX_PLAYERS:-16}"
  +gamemode "${GAMEMODE:-sandbox}"
)

[[ -n "${SERVER_NAME:-}" ]] && args+=(+hostname "\"$SERVER_NAME\"")
[[ -n "${WORKSHOP_COLLECTION:-}" ]] && args+=(+host_workshop_collection "$WORKSHOP_COLLECTION")

redacted=()

[[ -n "${SERVER_PASS:-}" ]] && redacted+=(+sv_password "$SERVER_PASS")
[[ -n "${RCON_PASS:-}" ]]   && redacted+=(+rcon_password "$RCON_PASS")
[[ -n "${SERVER_TOKEN:-}" ]] && redacted+=(+sv_setsteamaccount "$SERVER_TOKEN")

args+=(+map "${MAP:-gm_flatgrass}")

LogAction "Starting Server"
LogInfo "Server Args ${args[*]} ${#redacted[@]} args <redacted>"

./srcds_linux "${args[@]}" "${redacted[@]}"