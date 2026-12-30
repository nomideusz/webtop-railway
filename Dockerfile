FROM linuxserver/webtop:ubuntu-xfce-6f8b65f1-ls20

# Fail the build if a security update has not reached the mirror.
# Restore the image launcher when Chromium reinstalls its own desktop file.
ARG PASSWD_MIN=1:4.17.4-2ubuntu3.2
ARG SUDO_MIN=1.9.17p2-1ubuntu3.4
ARG CHROMIUM_MIN=156.0.8078.159-1xtradeb1.2604.1
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --only-upgrade passwd login.defs sudo chromium chromium-common chromium-l10n \
 && rm -rf /var/lib/apt/lists/* \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' passwd)" ge "$PASSWD_MIN" \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' sudo)" ge "$SUDO_MIN" \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' chromium)" ge "$CHROMIUM_MIN" \
 && sed -i 's#^Exec=[^ ]*#Exec=/usr/local/bin/wrapped-chromium#g' /usr/share/applications/chromium.desktop

# Retain MAX_RES for older bases. Selkies 2.3 uses the manual screen size
# set by 15-small-plan-resolution on services with less than 700 MiB.
ENV MAX_RES=3840x2160

# The Selkies 2.3 base has no nginx: Selkies serves the desktop itself, asking for
# CUSTOM_USER / PASSWORD (basic auth) on everything but its own GET /api/health, the template's
# healthcheck path. It listens on loopback :3002 here, behind railway-proxy on Railway's port, which
# relays it untouched and keeps answering the old /healthcheck path that services deployed from
# this repo still probe after an update.
ENV CUSTOM_PORT=3002 SELKIES_ADDR=127.0.0.1
COPY root/ /
RUN chmod +x /custom-cont-init.d/15-small-plan-resolution /custom-services.d/drop-file-cache /custom-services.d/railway-proxy /usr/local/bin/drop-file-cache /usr/local/bin/railway-proxy
