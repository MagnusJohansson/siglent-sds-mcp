# Base image pinned by digest; Dependabot proposes updates.
FROM node:26-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e AS builder
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts
COPY tsconfig.json ./
COPY src ./src
RUN npm run build

FROM node:26-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts
COPY --from=builder /app/build ./build
# Remove setuid/setgid bits (su, passwd, mount, ...), so nothing in the image
# can raise privileges even without --security-opt=no-new-privileges.
RUN find / -xdev -perm /6000 -type f -exec chmod a-s {} +
# Run as the base image's unprivileged "node" user (UID 1000). The app files
# stay owned by root, so the server can read them but not change them.
USER node
ENTRYPOINT ["node", "build/index.js"]
