FROM flaresolverr/flaresolverr@sha256:c80ae007ce2ccdcd217a12426e4f039ef763ff90738c808d38810c3e59323767
USER root
ARG CFT_VERSION=159.0.8154.59
# Upstream application stays unchanged. Replace old distro browser/driver together.
RUN apt-mark hold libgl1-mesa-dri adwaita-icon-theme \
 && apt-get update \
 && apt-get upgrade -y --no-install-recommends \
 && apt-get install -y --no-install-recommends unzip ca-certificates \
 && apt-get purge -y chromium chromium-common chromium-driver \
 && curl -fL --retry 2 "https://storage.googleapis.com/chrome-for-testing-public/${CFT_VERSION}/linux64/chrome-linux64.zip" -o /chrome.zip \
 && curl -fL --retry 2 "https://storage.googleapis.com/chrome-for-testing-public/${CFT_VERSION}/linux64/chromedriver-linux64.zip" -o /driver.zip \
 && unzip -q /chrome.zip -d /opt/chrome-cft \
 && unzip -q /driver.zip -d /opt/chrome-cft \
 && chmod 755 /opt/chrome-cft/chrome-linux64/chrome /opt/chrome-cft/chromedriver-linux64/chromedriver \
 && ln -sf /opt/chrome-cft/chrome-linux64/chrome /usr/bin/chromium \
 && ln -sf /opt/chrome-cft/chrome-linux64/chrome /usr/bin/google-chrome \
 && cp /opt/chrome-cft/chromedriver-linux64/chromedriver /app/chromedriver \
 && chown flaresolverr:flaresolverr /app/chromedriver \
 && chromium --version && /app/chromedriver --version \
 && dpkg-query -W libc6 libssl3 libbrotli1 \
 && rm -rf /var/lib/apt/lists/* /chrome.zip /driver.zip
USER flaresolverr
