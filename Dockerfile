FROM alpine:3.20
ARG SB_VER=1.11.0
RUN apk add --no-cache ca-certificates wget tar nginx && \
    wget -O /tmp/sb.tgz "https://github.com/SagerNet/sing-box/releases/download/v${SB_VER}/sing-box-${SB_VER}-linux-amd64.tar.gz" && \
    tar -xzf /tmp/sb.tgz -C /tmp && \
    mv "/tmp/sing-box-${SB_VER}-linux-amd64/sing-box" /usr/local/bin/sing-box && \
    rm -rf /tmp/* && chmod +x /usr/local/bin/sing-box
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENV PORT=8080 WS_PATH=/ws
EXPOSE 8080
ENTRYPOINT ["/entrypoint.sh"]
