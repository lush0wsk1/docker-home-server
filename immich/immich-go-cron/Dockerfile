FROM alpine:latest

RUN apk add --no-cache dcron curl

ARG IMMICH_GO_VERSION=v0.31.0
RUN curl -sL "https://github.com/simulot/immich-go/releases/download/${IMMICH_GO_VERSION}/immich-go_Linux_x86_64.tar.gz" \
  | tar -xz -C /usr/local/bin/ immich-go

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV IMMICH_SERVER=http://immich-server:2283
ENV IMPORT_SOURCE=/import
ENV CRON_SCHEDULE="0 */12 * * *"

ENTRYPOINT ["/entrypoint.sh"]
