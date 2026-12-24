# Stage 1: Build
FROM node:24-alpine@sha256:deb5d6677935319519001805859a80efb24b45a7e9e291f574809f3b938eba6f AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

# Stage 2: Production
FROM node:24-alpine@sha256:deb5d6677935319519001805859a80efb24b45a7e9e291f574809f3b938eba6f
# Patch OS packages against the current Alpine repo. The official node image
# is rebuilt on Node.js releases, so it can ship a stale busybox/ssl_client for
# weeks after Alpine publishes a fix (pinning a newer digest does not help
# while the tag still points at the same packages).
RUN apk --no-cache upgrade
WORKDIR /app
COPY --from=build /app .
COPY backup.sh backup.sh
# Run unprivileged as the node image's uid/gid 1000 (node), numeric so the host
# can resolve it. The backup only writes to /tmp, so the mounted /tmp/backup
# volume must be writable by uid 1000.
USER 1000:1000
CMD ["sh", "backup.sh"]
