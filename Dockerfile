# 公式イメージに WebDAV（mholt/caddy-webdav。Caddy の組織の外のモジュール）を足したもの。
# 公式の配布物にも Docker の公式イメージにも webdav は入っていないので、xcaddy で組み直す。
ARG CADDY_VERSION=2
FROM caddy:${CADDY_VERSION}-builder AS builder
RUN xcaddy build --with github.com/mholt/caddy-webdav

FROM caddy:${CADDY_VERSION}
COPY --from=builder /usr/bin/caddy /usr/bin/caddy
