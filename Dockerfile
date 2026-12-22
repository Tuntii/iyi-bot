FROM ubuntu:24.04 AS build
ARG IYI_VERSION=0.22.0
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates git gcc libc6-dev
RUN curl -fsSL --retry 5 --retry-all-errors "https://raw.githubusercontent.com/iyilang/iyi/v$IYI_VERSION/install.sh" | sh
WORKDIR /src
COPY iyi.mod iyi.sum iyi_bot.iyi ./
COPY iyi_bot iyi_bot
RUN PATH="$HOME/.local/bin:$PATH" iyi build --release iyi_bot.iyi -o /iyi-bot

FROM lscr.io/linuxserver/webtop:ubuntu-xfce
RUN apt-get update \
 && apt-get install -y --no-install-recommends xdotool imagemagick wget ca-certificates \
    xclip libreoffice-calc libreoffice-gtk3 python3-openpyxl python3-pyatspi gir1.2-atspi-2.0 \
 && wget -q -O /tmp/chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb \
 && apt-get install -y /tmp/chrome.deb \
 && rm -f /tmp/chrome.deb \
 && apt-get clean && rm -rf /var/lib/apt/lists/*

# The directories first: COPY --chmod=644 would give them 644 too, and Chrome could not enter.
RUN mkdir -p /etc/opt/chrome/policies/managed /usr/share/iyi-bot
COPY --chmod=644 desktop/chrome-policy.json /etc/opt/chrome/policies/managed/iyi-bot.json
COPY --chmod=644 desktop/xfce/ /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/
COPY --chmod=644 desktop/libreoffice.xcd /usr/lib/libreoffice/share/registry/iyi-bot.xcd
COPY --chmod=644 desktop/mousepad.gschema.override /usr/share/glib-2.0/schemas/90_iyi-bot.gschema.override
COPY --chmod=755 desktop/as-user desktop/chrome desktop/desktop-tree desktop/xfconf-merge /usr/local/bin/
COPY --chmod=755 desktop/init /custom-cont-init.d/iyi-bot
COPY --chmod=755 desktop/service /custom-services.d/iyi-bot
COPY --chmod=644 desktop/nginx.conf /etc/nginx/iyi-bot.conf
COPY --chmod=644 web/index.html /usr/share/iyi-bot/index.html
RUN xfconf-merge --self-test \
 && glib-compile-schemas /usr/share/glib-2.0/schemas \
 && sed -i 's#^Exec=/usr/bin/google-chrome-stable#Exec=/usr/local/bin/chrome#' \
      /usr/share/applications/google-chrome.desktop /usr/share/applications/com.google.Chrome.desktop \
 && for a in x-www-browser gnome-www-browser; do \
      update-alternatives --install /usr/bin/$a $a /usr/local/bin/chrome 300 && update-alternatives --set $a /usr/local/bin/chrome; \
    done \
 && sed -i 's#^  location /devmode#  include /etc/nginx/iyi-bot.conf;\n&#' /defaults/default.conf \
 && [ "$(grep -c iyi-bot.conf /defaults/default.conf)" = 2 ]
COPY --from=build /iyi-bot /usr/local/bin/iyi-bot

# No sudo: with it the desktop's user could read the keys. The screen keeps one size whoever looks at
# it, since the model clicks by pixel. The desktop moves aside to /desktop/ for the page at /.
ENV DISABLE_SUDO=true SUBFOLDER=/desktop/ TITLE=iyi-bot \
    SELKIES_MANUAL_RESOLUTION=true SELKIES_MANUAL_WIDTH=1280 SELKIES_MANUAL_HEIGHT=800
