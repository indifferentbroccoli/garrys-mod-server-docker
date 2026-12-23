<!-- markdownlint-disable-next-line -->
![marketing_assets_banner](https://github.com/user-attachments/assets/b8b4ae5c-06bb-46a7-8d94-903a04595036)
[![GitHub License](https://img.shields.io/github/license/indifferentbroccoli/garrys-mod-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/garrys-mod-server-docker/blob/main/LICENSE)
[![GitHub Release](https://img.shields.io/github/v/release/indifferentbroccoli/garrys-mod-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/garrys-mod-server-docker/releases)
[![GitHub Repo stars](https://img.shields.io/github/stars/indifferentbroccoli/garrys-mod-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/garrys-mod-server-docker)
[![Discord](https://img.shields.io/discord/798321161082896395?style=for-the-badge&label=Discord&labelColor=5865F2&color=6aa84f)](https://discord.gg/indifferentbroccoli)
[![Docker Pulls](https://img.shields.io/docker/pulls/indifferentbroccoli/garrys-mod-server-docker?style=for-the-badge&color=6aa84f)](https://hub.docker.com/r/indifferentbroccoli/garrys-mod-server-docker)

Game server hosting

Fast RAM, high-speed internet

Eat lag for breakfast

[Try our Garry's Mod server hosting free for 2 days!](https://indifferentbroccoli.com/garrys-mod-server-hosting)

## Garry's Mod Dedicated Server Docker

A Docker container for running a Garry's Mod dedicated server. Server files are downloaded with [DepotDownloader](https://github.com/SteamRE/DepotDownloader). 

## Server Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| CPU      | 2cores  | 4+cores     |
| RAM      | 4GB     | 8+GB        |
| Storage  | 20GB    | 40+GB       |

## How to use

Copy the .env.example file to a new file called .env. Then use either `docker compose` or `docker run`

> [!IMPORTANT]
> The server runs as user and group 1000, not root. The folder you mount must be owned by that user, for example `sudo chown -R 1000:1000 ./garrys-mod`.
> To use a different id, set `user: "1001:1001"` in docker compose or `--user 1001:1001` with docker run, and give your folder to that id instead.

### Docker compose

```yaml
services:
  garrys-mod:
    platform: linux/amd64
    image: indifferentbroccoli/garrys-mod-server-docker
    restart: unless-stopped
    container_name: garrys-mod
    stop_grace_period: 30s
    ports:
      - 27015:27015/tcp
      - 27015:27015/udp
      - 27020:27020/udp
    env_file:
      - .env
    volumes:
      - ./garrys-mod:/home/steam/garrys-mod
```

Then run:

```bash
docker compose up -d
```

### Docker Run

```bash
docker run -d \
    --restart unless-stopped \
    --platform linux/amd64 \
    --name garrys-mod \
    --stop-timeout 30 \
    -p 27015:27015/tcp \
    -p 27015:27015/udp \
    -p 27020:27020/udp \
    --env-file .env \
    -v ./garrys-mod:/home/steam/garrys-mod \
    indifferentbroccoli/garrys-mod-server-docker
```

## Environment Variables

| Variable                | Default                                    | Info                                                                                                     |
|-------------------------|--------------------------------------------|----------------------------------------------------------------------------------------------------------|
| SERVER_NAME             | Indifferent Broccoli Garry's Mod Server    | Name of the server.                                                                                      |
| SERVER_PASS             |                                            | Password required to join when connecting by ip.                                                         |
| RCON_PASS               |                                            | Password required to join when connecting to RCON. Blank disabled RCON.                                  |
| MAX_PLAYERS             | 16                                         | Maximum number of players.                                                                               |
| GAMEMODE                | sandbox                                    | Determine the gamemode loaded by the server. Takes a folder name, such as terrortown for TTT.            |
| MAP                     | gm_flatgrass                               | Determine the map loaded by the server.                                                                  |
| PORT                    | 27015                                      | Game & RCON port                                                                                         |
| INSTALL_CSS             | false                                      | Download and mount Counter-Strike: Source content, e.g. for CS:S maps                                    |
| SERVER_TOKEN            |                                            | Unique Steam Game Server Login Token (GSLT) - [Account Management Website](https://steamcommunity.com/dev/managegameservers) |
| WORKSHOP_COLLECTION     |                                            | Steam workshop collection loaded by the server                                                           |
| UPDATE_ON_START         | false                                      | Downloads/Updates the server on every startup.                                                           |
| BACKUPS_TO_KEEP         | 5                                          | Maximum number of backups that are kept on the server.                                                   |

## Server Settings

Settings can be edited in the config files located in `./garrys-mod/server-files/garrysmod/cfg/`. If a setting is applied in the server.cfg it will overwrite the .env.

## Addons

### Steam Workshop (recommended)

1. Create a [Workshop collection](https://steamcommunity.com/app/4000/workshop/) and add the addons you want. Make sure it isn't private.
2. Copy the ID from the end of the collection's URL and set it in your `.env`:

   WORKSHOP_COLLECTION=123456789

3. Recreate the container.

The server downloads the collection on startup.

### Manual install

Place each addon in its own folder, then restart the server:

    ./garrys-mod/server-files/garrysmod/addons/my_addon/

Folders such as `lua/` and `materials/` must be directly inside `my_addon/`.

> [!NOTE]
> Players may see missing textures or ERROR models if they don't have an addon's content. Either have them subscribe to your collection, or send it to them with [`resource.AddWorkshop`](https://wiki.facepunch.com/gmod/resource.AddWorkshop) (Advanced).

> [!IMPORTANT]
> Manually installed addons are not included in the automatic backups, so keep your own copy.

## Backups

Automated backups are created on start using tar and saved to ./garrys-mod/backups.

## Port Forwarding

Forward the following ports to your server:

* `27015/udp` - Game port
* `27015/tcp` - RCON port
* `27020/udp` - Query port

## Support

For issues and questions:
* GitHub Issues: [Report an issue](https://github.com/indifferentbroccoli/garrys-mod-server-docker/issues)
* Game Server Hosting: [indifferentbroccoli.com](https://indifferentbroccoli.com)
