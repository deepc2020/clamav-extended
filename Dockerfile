FROM clamav/clamav-debian:stable_base

RUN apt-get update && apt-get install -y --no-install-recommends python3-pip \
    && pip3 install --break-system-packages --no-cache-dir fangfrisch \
    && apt-get purge -y python3-pip \
    && apt-get autoremove -y \
    && rm -rf /var/lib/apt/lists/*

COPY fangfrisch.conf /etc/fangfrisch.conf
RUN chown clamav:clamav /etc/fangfrisch.conf

RUN printf '#!/bin/sh\n\
su -s /bin/sh clamav -c "fangfrisch --conf /etc/fangfrisch.conf initdb || true"\n\
(while true; do sleep 180; su -s /bin/sh clamav -c "fangfrisch --conf /etc/fangfrisch.conf refresh"; sleep 3420; done) &\n\
exec /init\n' > /entrypoint-custom.sh && chmod +x /entrypoint-custom.sh

ENTRYPOINT ["/entrypoint-custom.sh"]
