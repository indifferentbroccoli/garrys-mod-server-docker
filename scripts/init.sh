#!/bin/bash
source /home/steam/server/functions.sh

check_server_folder_permissions

cat /branding

handle_backups

install_or_update_server

install_or_update_content

term_handler() {
    local pid
    pid="$(pidof srcds_linux)"

    if [[ -n "$pid" ]]; then
        kill -SIGTERM $pid        # unquoted in case there's more than one
    else
        kill -SIGTERM "$killpid"  # still installing or starting up
    fi

    tail --pid="$killpid" -f /dev/null
}

trap 'term_handler' SIGTERM

/home/steam/server/start.sh &

killpid="$!"
wait "$killpid"