#!/usr/bin/env bash
# Starts Studio inside the sandbox container (sandbox/image/Dockerfile).
#   STUDIO_MODE=browser  Studio without a window; its page at http://127.0.0.1:<published port>/desk/ in the person's
#                        own browser (the default)
#   STUDIO_MODE=desktop  Studio's real window on a desktop shown in the browser (noVNC on 6080): Codespaces, or anyone
#                        who wants the window itself
#   STUDIO_MODE=both     the window, and its page forwarded too
# Anything else given as arguments runs instead (e.g. bash).
set -euo pipefail
[ $# -gt 0 ] && exec "$@"

H=/home/studio
CONF="$H/.config/priorstates-studio"
DATA="$H/.local/share/priorstates-studio"
LOGS="$H/.cache/studio-sandbox"
mkdir -p "$CONF" "$DATA" "$LOGS" /work 2>/dev/null || true

# First start: the settings for a sandbox. The phone port stays on the container's loopback (no phone pairing from
# inside a sandbox); updates come with a new image, not from inside.
if [ ! -f "$CONF/config.json" ]; then
  cat > "$CONF/config.json" <<'EOF'
{"port": 8899, "bind": "127.0.0.1", "tls": false, "desk_port": 8898, "library_port": 8897, "check_updates": false}
EOF
fi
# A first folder to work in, with a note on where things are.
if [ ! -f /work/README-sandbox.md ] && [ -w /work ]; then
  cp /usr/local/share/studio-sandbox/welcome.md /work/README-sandbox.md 2>/dev/null || true
fi

# Studio's page takes only the browser on its own computer (127.0.0.1, by Host and Origin). The forwarder makes the
# published port's visitors arrive from the container's loopback, under the same user; the port is published to the
# computer's 127.0.0.1 only, so it is still only the person at that computer.
# Not in a Codespace: a browser there reaches ports through GitHub's own address (…app.github.dev), which Studio's
# page refuses, and Studio's apps live on <app>.localhost addresses that would point at the person's own computer.
# There Studio is used through its window (6080); VS Code on a desktop can forward 8898 itself.
if [ -z "${CODESPACE_NAME:-}" ]; then
  socat TCP-LISTEN:18898,fork,reuseaddr,bind=0.0.0.0 TCP:127.0.0.1:8898 >"$LOGS/forward.log" 2>&1 &
fi

stop() { kill $(jobs -p) 2>/dev/null || true; wait || true; exit 0; }
trap stop TERM INT

case "${STUDIO_MODE:-browser}" in
  browser)
    priorstates-studio --headless >"$LOGS/studio.log" 2>&1 &
    ;;
  desktop|both)
    export DISPLAY=:1
    Xvfb :1 -screen 0 "${STUDIO_SCREEN:-1600x1000}x24" -nolisten tcp >"$LOGS/xvfb.log" 2>&1 &
    for _ in $(seq 50); do [ -e /tmp/.X11-unix/X1 ] && break; sleep 0.1; done
    # the desktop is only reachable through the published port (127.0.0.1) or Codespaces' private forward
    x11vnc -display :1 -localhost -nopw -forever -shared -quiet -rfbport 5900 >"$LOGS/vnc.log" 2>&1 &
    websockify --web /usr/share/novnc 6080 127.0.0.1:5900 >"$LOGS/novnc.log" 2>&1 &
    # WebKit's own sandbox needs user namespaces, which an unprivileged container doesn't give; the container is the
    # sandbox here.
    export WEBKIT_DISABLE_SANDBOX_THIS_IS_DANGEROUS=1 WEBKIT_DISABLE_COMPOSITING_MODE=1 LIBGL_ALWAYS_SOFTWARE=1
    dbus-run-session -- bash -c 'openbox >/dev/null 2>&1 & sleep 0.5; exec priorstates-studio' >"$LOGS/studio.log" 2>&1 &
    ;;
  *) echo "STUDIO_MODE must be browser, desktop or both" >&2; exit 2;;
esac

for _ in $(seq 120); do
  if curl -fs -o /dev/null http://127.0.0.1:8898/desk/; then break; fi
  sleep 0.5
done
echo "PriorStates Studio $(priorstates-studio --version 2>/dev/null | awk '{print $2}') is running in the sandbox."
case "${STUDIO_MODE:-browser}" in
  browser) echo "Open its page: http://127.0.0.1:<the port you published 18898 to>/desk/";;
  *)       echo "Open its window: http://127.0.0.1:<the port you published 6080 to>/vnc.html?autoconnect=1&resize=scale";;
esac
wait -n || true
echo "Studio stopped; see $LOGS/studio.log" >&2
tail -n 30 "$LOGS/studio.log" >&2 || true
exit 1
