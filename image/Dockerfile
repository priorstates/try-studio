# PriorStates Studio in a container: the released Linux package, nothing else of the person's.
# Built by the studio-sandbox command (build) and by this repo's workflow, which publishes ghcr.io/priorstates/studio.
#
#   docker build -t priorstates/studio sandbox/image
#   docker build --build-arg STUDIO_VERSION=0.5.117 --build-arg AGENTS="" -t priorstates/studio sandbox/image
#
# STUDIO_VERSION: "latest" reads the release feed; a version number takes that release. The package's sha256 from the
# feed is checked before it is installed. AGENTS: the coding agents' command-line tools to put in the image (npm
# packages); "" for none. Studio's free starter AI works without any.
FROM ubuntu:24.04

ARG STUDIO_VERSION=latest
ARG FEED=https://priorstates.com/download/palmtop-hub/latest.json
ARG AGENTS="@anthropic-ai/claude-code @openai/codex"
ARG NODE_MAJOR=22

ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 TZ=Etc/UTC

# Tools Studio and the agents use (git, ssh, python), the forwarder (socat), and the desktop shown in a browser
# (Xvfb, openbox, x11vnc, noVNC) for Studio's real window.
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git openssh-client python3 python3-venv python3-pip jq socat sudo less nano \
      xvfb openbox x11vnc novnc websockify dbus-x11 fonts-dejavu fonts-noto-color-emoji xdg-utils \
    && rm -rf /var/lib/apt/lists/*

# Studio: the package from the release feed, checked against the feed's sha256.
RUN set -eu; \
    curl -fsSL "$FEED" -o /tmp/feed.json; \
    if [ "$STUDIO_VERSION" = latest ] || [ "$STUDIO_VERSION" = "$(jq -r .version /tmp/feed.json)" ]; then \
      url=$(jq -r '.packages["linux-deb"].url' /tmp/feed.json); sum=$(jq -r '.packages["linux-deb"].sha256' /tmp/feed.json); \
    else \
      url="https://priorstates.com/download/palmtop-hub/PriorStatesStudio-${STUDIO_VERSION}-amd64.deb"; sum=""; \
    fi; \
    curl -fsSL "$url" -o /tmp/studio.deb; \
    if [ -n "$sum" ]; then echo "$sum  /tmp/studio.deb" | sha256sum -c -; fi; \
    apt-get update; apt-get install -y --no-install-recommends /tmp/studio.deb; \
    rm -rf /var/lib/apt/lists/* /tmp/studio.deb /tmp/feed.json; \
    priorstates-studio --version

# The coding agents' tools, on Node from NodeSource. Each person signs in with their own account, inside the container.
RUN set -eu; if [ -n "$AGENTS" ]; then \
      curl -fsSL "https://deb.nodesource.com/setup_${NODE_MAJOR}.x" | bash -; \
      apt-get install -y --no-install-recommends nodejs; rm -rf /var/lib/apt/lists/*; \
      npm install -g $AGENTS; npm cache clean --force; \
    fi

# One ordinary user. sudo inside the container is allowed (an agent may need apt): the container's root is not the
# computer's, as long as the container runs unprivileged and without the Docker socket, which studio-sandbox never adds.
RUN set -eu; \
    if id ubuntu >/dev/null 2>&1; then userdel -r ubuntu; fi; \
    useradd -m -u 1000 -s /bin/bash studio; \
    echo 'studio ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/studio; chmod 0440 /etc/sudoers.d/studio; \
    mkdir -p /work && chown studio:studio /work

# Symbols Studio's menus use, which DejaVu and Noto Color Emoji don't have (a window in the container draws with these),
# and the libraries the headless Chrome Studio downloads needs to start (the AI looks at what it built with it).
RUN apt-get update && apt-get install -y --no-install-recommends fonts-noto-core fonts-symbola \
      libnss3 libnspr4 libasound2t64 \
    && rm -rf /var/lib/apt/lists/*

COPY openbox-rc.xml /etc/xdg/openbox/rc.xml
COPY entrypoint.sh /usr/local/bin/studio-sandbox-entry
COPY welcome.md /usr/local/share/studio-sandbox/welcome.md
# the desktop's address opens Studio's window straight away (Codespaces opens the port's root), not a file list
RUN printf '%s\n' '<!doctype html><meta charset="utf-8"><title>PriorStates Studio</title>' \
      '<meta http-equiv="refresh" content="0; url=vnc.html?autoconnect=1&amp;resize=scale&amp;reconnect=1">' \
      '<a href="vnc.html?autoconnect=1&amp;resize=scale&amp;reconnect=1">Open Studio</a>' > /usr/share/novnc/index.html
RUN chmod 0755 /usr/local/bin/studio-sandbox-entry

LABEL org.opencontainers.image.source="https://github.com/priorstates/try-studio" \
      org.opencontainers.image.title="PriorStates Studio sandbox" \
      org.opencontainers.image.description="PriorStates Studio in a container of its own: try it, or keep it, without it touching your computer." \
      org.opencontainers.image.url="https://priorstates.com/"

USER studio
WORKDIR /home/studio
# 18898: Studio's page, forwarded so the browser on the computer counts as local. 6080: the desktop with Studio's
# window (noVNC). Publish them to 127.0.0.1 only (studio-sandbox does).
EXPOSE 18898 6080
ENV STUDIO_MODE=browser STUDIO_SCREEN=1600x1000
ENTRYPOINT ["/usr/local/bin/studio-sandbox-entry"]
