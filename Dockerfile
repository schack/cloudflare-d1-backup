# Stage 1: Build
FROM node:24-alpine@sha256:deb5d6677935319519001805859a80efb24b45a7e9e291f574809f3b938eba6f AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

# Stage 2: Production
FROM node:24-alpine@sha256:deb5d6677935319519001805859a80efb24b45a7e9e291f574809f3b938eba6f
WORKDIR /app
COPY --from=build /app .
COPY backup.sh backup.sh
# Run unprivileged as the node image's uid/gid 1000 (node), numeric so the host
# can resolve it. The backup only writes to /tmp, so the mounted /tmp/backup
# volume must be writable by uid 1000.
USER 1000:1000
CMD ["sh", "backup.sh"]
