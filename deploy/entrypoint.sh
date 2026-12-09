#!/bin/sh
# Build .dev.vars from the pod environment, then run the Worker locally on workerd.
set -eu

node -e '
const fs = require("fs");
const keep = /^(ACUMATICA_|REDACT_)|^(COOKIE_ENCRYPTION_KEY|ADMIN_SECRET)$/;
const lines = Object.entries(process.env)
  .filter(([k]) => keep.test(k))
  .map(([k, v]) => `${k}=${JSON.stringify(v)}`);
fs.writeFileSync(".dev.vars", lines.join("\n") + "\n", { mode: 0o600 });
console.log("dev.vars written:", lines.map((l) => l.split("=")[0]).join(", "));
'

# --local-upstream/--upstream-protocol make request.url resolve to the public
# https origin, so the OAuth redirect_uri is https://$PUBLIC_HOST/callback
# even though TLS is terminated by the ingress.
exec npx wrangler dev \
  --config wrangler.k3s.jsonc \
  --local \
  --ip 0.0.0.0 --port 8787 \
  --persist-to /data \
  --local-upstream "${PUBLIC_HOST:?PUBLIC_HOST is required}" \
  --upstream-protocol https
