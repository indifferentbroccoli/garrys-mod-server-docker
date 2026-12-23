#!/bin/bash

LogInfo()    { printf '%s\n' "$1"; }
LogWarn()    { printf '\033[1;33m%s\033[0m\n' "$1"; }
LogError()   { printf '\033[1;31m%s\033[0m\n' "$1"; }
LogSuccess() { printf '\033[1;32m%s\033[0m\n' "$1"; }
LogAction()  { printf '\033[1;36m==== %s ====\033[0m\n' "$1"; }

check_server_folder_permissions() {
    if [ -n "$(find $BASE_DIR ! -type l ! -writable -print -quit 2>/dev/null)" ]; then
        LogError "Folder $GAME_NAME is not writable by user $(id -u):$(id -g)"
        LogError "Give the folder you mounted to that user, e.g. sudo chown -R $(id -u):$(id -g) ./$GAME_NAME"
        exit 1
    fi
}

is_server_installed() {
    [ -f "$SERVER_DIR/srcds_linux" ]
}

do_download_from_steam() {
    local app_id="$1" dir="$2" expected="$3"
    LogAction "Downloading ${app_id} to ${dir}"

    local args=(
        -os linux
        -osarch 64
        -dir "$dir"
        -app "$app_id"
        -validate
    )

    LogInfo "Depot Downloader Args: ${args[*]}"

    if ! /depotdownloader/DepotDownloader "${args[@]}"; then
        LogError "Download failed"
        return 1
    fi

    [[ -e "$dir/$expected" ]] || return 1

    LogSuccess "${app_id} Downloaded"
}

install_or_update_server() {
    if [ "${UPDATE_ON_START:-false}" = "true" ] || ! is_server_installed; then
        if ! do_download_from_steam 4020 "${SERVER_DIR}" srcds_linux; then
            is_server_installed || exit 1
            LogWarn "Update failed, starting the installed version"
        fi
    else
        LogWarn "UPDATE_ON_START is false, skipping server update"
    fi
}

install_or_update_content() {
    if [[ "${INSTALL_CSS:-false}" == "true" ]]; then
        css_dir="${SERVER_DIR}/content/css"
        mount_cfg="${SERVER_DIR}/garrysmod/cfg/mount.cfg"

        if [[ ! -f "$css_dir/.installed" ]]; then
            if do_download_from_steam 232330 "$css_dir" cstrike; then
                touch "$css_dir/.installed"
            else
                echo "WARN: CS:S install failed, starting without it" >&2
            fi
        fi

        if [[ -f "$css_dir/.installed" ]]; then
            [[ -f "$mount_cfg" ]] || printf '"mountcfg"\n{\n}\n' > "$mount_cfg"

            if ! grep -qE '^[[:space:]]*"cstrike"' "$mount_cfg"; then
                sed -i "0,/^[[:space:]]*{/s||&\n\t\"cstrike\"\t\"$css_dir/cstrike\"|" "$mount_cfg"
            fi
        fi
    fi
}

do_create_backup() {
    LogAction "Creating Server Backup"
    local name="backup-$(date +%Y%m%d-%H%M%S).tar.gz"
    local backup_directories=(
        data
        cfg
        settings
        sv.db
    )
    local existing_directories=()

    local item
    for item in "${backup_directories[@]}"; do
        [[ -e "$SERVER_DIR/garrysmod/$item" ]] && existing_directories+=("$item")
    done

    if (( ${#existing_directories[@]} == 0 )); then
        LogWarn "Nothing to back up yet, skipping"
        return 0
    fi

    mkdir -p "$BACKUP_DIR" || return 1

    if tar -czf "$BACKUP_DIR/$name.tmp" -C "$SERVER_DIR/garrysmod" "${existing_directories[@]}"; then
        mv "$BACKUP_DIR/$name.tmp" "$BACKUP_DIR/$name"
    else
        rm -f "$BACKUP_DIR/$name.tmp"
        LogError "WARN: backup failed" >&2
        return 1
    fi
}

do_rotate_backup() {
    local num_backups=${BACKUPS_TO_KEEP:-5}
    ls -1t "$BACKUP_DIR"/backup-*.tar.gz 2>/dev/null \
        | tail -n +$((num_backups + 1)) | xargs -r rm -f
}

handle_backups() {
    do_create_backup
    do_rotate_backup
}