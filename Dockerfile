FROM alpine:3.25.0@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc
LABEL org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.source="https://github.com/axordotnet/wireguard-docker-alpine" \
      org.opencontainers.image.description="WireGuard tools and userspace fallback on Alpine Linux"
RUN apk upgrade --no-cache && apk add --no-cache wireguard-go wireguard-tools iproute2 bash iptables
COPY wg-quick-mode.sh /usr/local/lib/wg-quick-mode.sh
RUN grep -q '^# ~~ function override insertion point ~~$' /usr/bin/wg-quick \
    && sed -i '/^# ~~ function override insertion point ~~$/a source /usr/local/lib/wg-quick-mode.sh' /usr/bin/wg-quick
COPY healthcheck.sh /usr/local/bin/wireguard-healthcheck
RUN chmod 755 /usr/local/bin/wireguard-healthcheck
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 CMD ["/usr/local/bin/wireguard-healthcheck"]
COPY entrypoint.sh /usr/local/bin/wireguard-entrypoint
RUN chmod 755 /usr/local/bin/wireguard-entrypoint
ENTRYPOINT ["/usr/local/bin/wireguard-entrypoint"]
