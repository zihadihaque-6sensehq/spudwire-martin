FROM ghcr.io/maplibre/martin:v0.15.0

WORKDIR /config

COPY martin.yaml /config/martin.yaml
COPY martin-lands.yaml /config/martin-lands.yaml
COPY docker-entrypoint.sh /usr/local/bin/spudwire-martin-entrypoint.sh

RUN chmod +x /usr/local/bin/spudwire-martin-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/spudwire-martin-entrypoint.sh"]
