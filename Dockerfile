FROM ubuntu:24.04

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive \
    WINEPREFIX=/home/steam/.wine \
    WINEDEBUG=-all \
    DISPLAY=:1.0 \
    PUID=1000 \
    PGID=1000

# Install dependencies
RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
    ca-certificates \
    wget \
    curl \
    lib32gcc-s1 \
    wine64 \
    wine32 \
    winbind \
    xvfb \
    cabextract \
    software-properties-common && \
    rm -rf /var/lib/apt/lists/*

# Install winetricks
RUN wget https://raw.githubusercontent.com/Winetricks/winetricks/master/src/winetricks -O /usr/local/bin/winetricks && \
    chmod +x /usr/local/bin/winetricks

# Create steam user
RUN groupadd -g ${PGID} steam && \
    useradd -u ${PUID} -g steam -m steam && \
    mkdir -p /home/steam/.wine /home/steam/starrupture-server /home/steam/steamcmd && \
    chown -R steam:steam /home/steam

USER steam
WORKDIR /home/steam

# Download and install SteamCMD
RUN cd /home/steam/steamcmd && \
    wget https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz && \
    tar -xvzf steamcmd_linux.tar.gz && \
    rm steamcmd_linux.tar.gz

# Initialize Wine prefix and install dependencies
RUN wine wineboot --init && \
    wineserver -w && \
    winetricks -q dotnet48 vcrun2022 && \
    wineserver -w

# Copy start script
COPY --chown=steam:steam start.sh /home/steam/start.sh
RUN chmod +x /home/steam/start.sh

# Expose ports
# 28018/UDP - Game port
# 28015/UDP - Query port
EXPOSE 28018/udp 28015/udp

# Volume for persistent data
VOLUME ["/home/steam/starrupture-server"]

CMD ["/home/steam/start.sh"]
