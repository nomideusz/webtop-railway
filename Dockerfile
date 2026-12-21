FROM linuxserver/webtop:ubuntu-xfce-14282511-ls17

# Force a new apt layer for the Chromium security release. Keep the image launcher
# when the package reinstalls its own copy. Fail if the mirror is still behind.
ARG CHROMIUM_MIN=156.0.8078.159-1xtradeb1.2604.1
RUN apt-get update \
 && apt-get install -y --only-upgrade chromium chromium-common chromium-l10n \
 && rm -rf /var/lib/apt/lists/* \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' chromium)" ge "$CHROMIUM_MIN" \
 && mv /usr/bin/chromium /usr/bin/chromium-browser \
 && sed -i 's#^Exec=[^ ]*#Exec=/usr/local/bin/wrapped-chromium#g' /usr/share/applications/chromium.desktop

# MAX_RES capped the old base's Xvfb (15360x8640 pinned ~600 MB). Selkies 2.3 starts its own
# Xvfb and sizes the screen to the viewer's window; a 4K window peaked at 331-487 MB under a
# 512 MB limit in testing, with no OOM kill, so nothing is locked. Kept for older bases.
ENV MAX_RES=3840x2160

# The Selkies 2.3 base has no nginx: Selkies serves the desktop itself, asking for
# CUSTOM_USER / PASSWORD (basic auth) on everything but its own GET /api/health, the template's
# healthcheck path. It listens on loopback :3002 here, behind railway-proxy on Railway's port, which
# relays it untouched and keeps answering the old /healthcheck path that services deployed from
# this repo still probe after an update.
ENV CUSTOM_PORT=3002 SELKIES_ADDR=127.0.0.1
COPY root/ /
RUN chmod +x /custom-services.d/drop-file-cache /custom-services.d/railway-proxy /usr/local/bin/drop-file-cache /usr/local/bin/railway-proxy
