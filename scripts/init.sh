#!/bin/sh

echo "\e[0;32m*****STARTING INSTALL/UPDATE*****\e[0m"

# ---------------------------------------------------------------
# UPDATE_ON_START=true  -> оновлюємо гру і моди через SteamCMD
# UPDATE_ON_START=false -> нічого не качаємо, лише запускаємо сервер
# (гра має вже лежати в томі ./game, див. docker-compose.yml)
# ---------------------------------------------------------------
UPDATE_ON_START="${UPDATE_ON_START:-true}"
GAME_BIN="/home/steam/server/barotrauma/DedicatedServer"

if [ "${UPDATE_ON_START}" = "true" ] ; then
    SKIP_UPDATE=false
else
    SKIP_UPDATE=true
    echo "\e[0;33m*****UPDATE SKIPPED (UPDATE_ON_START=false)*****\e[0m"
    if [ ! -x "${GAME_BIN}" ] ; then
        echo "ERROR: гри немає в /home/steam/server/barotrauma. Запусти один раз з UPDATE_ON_START=true."
        exit 1
    fi
fi

# Спочатку створюємо папки, потім виставляємо права
# (інакше на чистому старті вони створюються від root)
mkdir -p /home/steam/server/barotrauma
mkdir -p /barotrauma/mods
mkdir -p /barotrauma/saves
mkdir -p /barotrauma/config
mkdir -p /barotrauma/submarines

chown -R steam:steam /barotrauma/mods
chown -R steam:steam /barotrauma/saves
chown -R steam:steam /barotrauma/config
chown -R steam:steam /barotrauma/submarines

if [ "${SKIP_UPDATE}" = false ] ; then
    chown -R steam:steam /home/steam/server/barotrauma

    # Завантажуємо з ретраями
    for i in 1 2 3 4 5; do
        echo "=== Спроба $i ==="
        su steam -c '/home/steam/steamcmd/steamcmd.sh \
            +@ShutdownOnFailedCommand 1 \
            +@NoPromptForPassword 1 \
            +force_install_dir "/home/steam/server/barotrauma" \
            +login anonymous \
            +app_update 1026340 validate \
            +quit' && break || sleep 5
    done

    echo "\e[0;32m*****INSTALL/UPDATE COMPLETE*****\e[0m"
fi

mkdir -p "${MOUNTPATH}/config"
mkdir -p "${MOUNTPATH}/submarines"
mkdir -p "${MOUNTPATH}/saves"
mkdir -p "${MOUNTPATH}/mods"

CLIENTPERM_TEMPLATE=/home/steam/server/clientpermissions_template.xml
SERVERSETT_TEMPLATE=/home/steam/server/serversettings_template.xml
CONFIG_PLAYER_TEMPLATE=/home/steam/server/config_player_template.xml

SERVERSETTINGS=${GAMEPATH}/serversettings.xml
PLAYERSETTINGS=${GAMEPATH}/config_player.xml
CLIENTPERM=${GAMEPATH}/Data/clientpermissions.xml

MNT_SERVERSETTINGS=${MOUNTPATH}/config/serversettings.xml
MNT_PLAYERSETTINGS=${MOUNTPATH}/config/config_player.xml
MNT_CLIENTPERM=${MOUNTPATH}/config/clientpermissions.xml

# serversettings.xml
if [ ! -f "${MNT_SERVERSETTINGS}" ] ; then
    echo "\e[0;32m*****CREATING SERVERSETTINGS.XML:*****\e[0m"
    cp "${SERVERSETT_TEMPLATE}" "${MNT_SERVERSETTINGS}"
    [ -n "${SERVERNAME}" ]  && echo "SERVERNAME=${SERVERNAME}"    && sed -i "s/ServerName=.*/ServerName=\"${SERVERNAME}\"/"    "${MNT_SERVERSETTINGS}"
    [ -n "${PASSWORD}" ]    && echo "PASSWORD=redacted"           && sed -i "s/password=.*/password=\"${PASSWORD}\"/"          "${MNT_SERVERSETTINGS}"
    [ -n "${PUBLICITY}" ]   && echo "PUBLICITY=${PUBLICITY}"      && sed -i "s/IsPublic=.*/IsPublic=\"${PUBLICITY}\"/"         "${MNT_SERVERSETTINGS}"
    [ -n "${PORT}" ]        && echo "PORT=${PORT}"                && sed -i "s/port=.*/port=\"${PORT}\"/"                      "${MNT_SERVERSETTINGS}"
    [ -n "${QUERYPORT}" ]   && echo "QUERYPORT=${QUERYPORT}"      && sed -i "s/queryport=.*/queryport=\"${QUERYPORT}\"/"       "${MNT_SERVERSETTINGS}"
    [ -n "${MAX_PLAYERS}" ] && echo "MAX_PLAYERS=${MAX_PLAYERS}"  && sed -i "s/maxplayers=.*/maxplayers=\"${MAX_PLAYERS}\"/"   "${MNT_SERVERSETTINGS}"
fi

# clientpermissions.xml
if [ ! -f "${MNT_CLIENTPERM}" ] ; then
    echo "\e[0;32m*****CREATING CLIENTPERMISSIONS.XML:*****\e[0m"
    if [ -n "${OWNER_STEAMNAME}" ] && [ -n "${OWNER_STEAMID}" ] ; then
        echo "OWNER_STEAMNAME=${OWNER_STEAMNAME}"
        echo "OWNER_STEAMID=${OWNER_STEAMID}"
        cp "${CLIENTPERM_TEMPLATE}" "${MNT_CLIENTPERM}"
        sed -i "s/name=BARO_OWNER_STEAMNAME/name=\"${OWNER_STEAMNAME}\"/" "${MNT_CLIENTPERM}"
        sed -i "s/accountid=BARO_OWNER_STEAMID/accountid=\"${OWNER_STEAMID}\"/" "${MNT_CLIENTPERM}"
    else
        cp "${CLIENTPERM}" "${MNT_CLIENTPERM}"
    fi
fi

# config_player.xml
if [ ! -f "${MNT_PLAYERSETTINGS}" ] ; then
    echo "\e[0;32m*****CREATING CONFIG_PLAYER.XML:*****\e[0m"
    cp "${CONFIG_PLAYER_TEMPLATE}" "${MNT_PLAYERSETTINGS}"
    [ -n "${LANGUAGE}" ] && sed -i "s/language=\".*\"/language=\"${LANGUAGE}\"/" "${MNT_PLAYERSETTINGS}"
fi

# Symlinks
rm -f "${SERVERSETTINGS}" "${CLIENTPERM}" "${PLAYERSETTINGS}"
ln -sf "${MNT_SERVERSETTINGS}" "${SERVERSETTINGS}"
ln -sf "${MNT_PLAYERSETTINGS}" "${PLAYERSETTINGS}"
ln -sf "${MNT_CLIENTPERM}"     "${CLIENTPERM}"

# Submarines / saves / mods
mkdir -p "${GAMEPATH}/Submarines/Added"
mkdir -p "${SAVEPATH}"
mkdir -p "${MODPATH}"

# Копіюємо лише якщо це ще не symlink (при перезапуску контейнера вони вже symlink)
[ ! -L "${GAMEPATH}/Submarines/Added" ] && cp -nR "${GAMEPATH}/Submarines/Added/." "${MOUNTPATH}/submarines"
[ ! -L "${SAVEPATH}" ]                  && cp -nR "${SAVEPATH}/."                  "${MOUNTPATH}/saves"
[ ! -L "${MODPATH}" ]                   && cp -nR "${MODPATH}/."                   "${MOUNTPATH}/mods"

rm -rf "${GAMEPATH}/Submarines/Added" "${SAVEPATH}" "${MODPATH}"

ln -sf "${MOUNTPATH}/submarines" "${GAMEPATH}/Submarines/Added"
ln -sf "${MOUNTPATH}/saves"      "${SAVEPATH}"
ln -sf "${MOUNTPATH}/mods"       "${MODPATH}"

# Завантажуємо моди (пропускається при UPDATE_ON_START=false)
MODS_LIST=/home/steam/server/mods.txt

if [ "${SKIP_UPDATE}" = false ] && [ -f "${MODS_LIST}" ] ; then
    echo "\e[0;32m*****DOWNLOADING MODS*****\e[0m"

    STEAM_CMD=""
    while IFS= read -r line; do
        line=$(echo "$line" | tr -d '\r' | xargs)
        case "$line" in
            '#'*|'') continue ;;
        esac
        case "$line" in
            *[!0-9]*) echo "Skipping invalid ID: $line"; continue ;;
        esac
        echo "Adding mod: $line"
        STEAM_CMD="${STEAM_CMD} +workshop_download_item 602960 ${line}"
    done < "${MODS_LIST}"

    if [ -n "${STEAM_CMD}" ] ; then
        su steam -c "/home/steam/steamcmd/steamcmd.sh \
            +login anonymous \
            ${STEAM_CMD} \
            +quit"
    fi

    WORKSHOP_PATH="/home/steam/Steam/steamapps/workshop/content/602960"

    if [ -d "${WORKSHOP_PATH}" ] ; then
        for mod_dir in "${WORKSHOP_PATH}"/*/; do
            mod_id=$(basename "$mod_dir")
            echo "Installing mod: $mod_id"
            rm -rf "${MODPATH}/${mod_id}"
            mkdir -p "${MODPATH}/${mod_id}"
            cp -R "${mod_dir}." "${MODPATH}/${mod_id}/"
        done
    fi
fi

# Створюємо папку WorkshopMods щоб сервер не крашився
mkdir -p "/home/steam/server/barotrauma/Daedalic Entertainment GmbH/Barotrauma/WorkshopMods"
chown -R steam:steam "/home/steam/server/barotrauma/Daedalic Entertainment GmbH"

# Права, щоб steam міг писати збереження, моди, субмарини і конфіги
chown -R steam:steam "${MOUNTPATH}/config" "${MOUNTPATH}/saves" "${MOUNTPATH}/mods" "${MOUNTPATH}/submarines"
chmod -R 755 "${MOUNTPATH}/config"

# Запускаємо від steam
cd /home/steam/server/barotrauma
echo "602960" > steam_appid.txt
chown steam:steam steam_appid.txt

exec su steam -c "/home/steam/server/barotrauma/DedicatedServer"