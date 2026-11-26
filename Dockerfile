# syntax=docker/dockerfile:1
FROM alpine:latest AS builder
RUN apk add --no-cache curl unzip \
  && curl -fsSL -o /tmp/xray.zip https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip \
  && unzip -q /tmp/xray.zip -d /tmp/xray

FROM alpine:latest
COPY --from=builder /tmp/xray/xray /usr/local/bin/xray
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
EXPOSE 8080
CMD ["/entrypoint.sh"]
