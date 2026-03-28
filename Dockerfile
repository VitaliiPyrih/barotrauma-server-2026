FROM cm2network/steamcmd:root
LABEL maintainer="thijs@loef.dev"

RUN dpkg --add-architecture i386; apt-get update; apt-get upgrade -y; apt-get install --no-install-recommends -y \
    libgcc1 \
    lib32stdc++6 \
    libicu-dev \
    wget \
    && apt-get clean autoclean \
    && apt-get autoremove -y \
    && rm -rf /var/lib/apt/lists/*

ENV MOUNTPATH=/barotrauma \
    GAMEPATH=/home/steam/server/barotrauma \
    SERVERNAME= \
    PASSWORD= \
    PUBLICITY=true \
    LANGUAGE=English \
    PORT=27018 \
    QUERYPORT=27019 \
    OWNER_STEAMNAME= \
    OWNER_STEAMID= \
    MAX_PLAYERS=10 \
    INSTALL_LUA=

ENV SAVEPATH="${GAMEPATH}/Daedalic Entertainment GmbH/Barotrauma/Multiplayer" \
    MODPATH="${GAMEPATH}/LocalMods"

RUN mkdir -p /home/steam/server/barotrauma \
    && mkdir -p /barotrauma \
    && chown -R steam:steam /home/steam/server \
    && chown -R steam:steam /barotrauma \
    && chmod -R 755 /barotrauma \
    && chmod -R 755 /home/steam/server

COPY ./scripts/* /home/steam/server/
RUN chmod +x /home/steam/server/init.sh

WORKDIR /home/steam/server

EXPOSE 27018/udp
EXPOSE 27019/udp
ENTRYPOINT ["/home/steam/server/init.sh"]