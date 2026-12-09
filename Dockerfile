# Dev image: runs the Cloudflare Worker locally on workerd via `wrangler dev`.
# Not the production path (that is `wrangler deploy` to Cloudflare).
FROM node:22-bookworm-slim

ENV NODE_ENV=development \
    WRANGLER_SEND_METRICS=false \
    CI=true \
    HOME=/home/node

WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN mkdir -p /data /app/.wrangler && chown -R node:node /data /app /home/node

USER node
EXPOSE 8787
ENTRYPOINT ["/app/deploy/entrypoint.sh"]
