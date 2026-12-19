ARG PLAYWRIGHT_IMAGE=mcr.microsoft.com/playwright:latest
FROM ${PLAYWRIGHT_IMAGE}

ARG BROWSER=firefox
ARG MCP_VERSION=latest
ARG PLAYWRIGHT_VERSION=""

ENV NPM_CONFIG_UPDATE_NOTIFIER=false
ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright

# Verification script: fails the build unless the browser binary exists at
# the exact path the MCP server's playwright-core expects.
COPY <<'EOF' /tmp/verify-browser.js
const fs = require("fs");
const mcpRoot = process.argv[2];
const browser = process.argv[3];
const pwPath = require.resolve("playwright-core", { paths: [mcpRoot] });
const pw = require(pwPath);
const pkg = require(require.resolve("playwright-core/package.json", { paths: [mcpRoot] }));
const exe = pw[browser].executablePath();
fs.accessSync(exe, fs.constants.X_OK);
console.log(`verified: ${exe} (playwright-core ${pkg.version})`);
EOF

RUN set -eux; \
    case "$BROWSER" in \
      firefox|webkit|chromium) ;; \
      *) echo "Unsupported BROWSER=$BROWSER" && exit 1 ;; \
    esac; \
    npm install -g "@playwright/mcp@${MCP_VERSION}"; \
    MCP_ROOT="$(npm root -g)/@playwright/mcp"; \
    # No pin given -> ask the MCP server's own playwright-core which version it needs
    if [ -z "$PLAYWRIGHT_VERSION" ]; then \
      PLAYWRIGHT_VERSION="$(node -p "require(require.resolve('playwright-core/package.json',{paths:[process.argv[1]]})).version" "$MCP_ROOT")"; \
    fi; \
    echo "==> Aligning CLI playwright@$PLAYWRIGHT_VERSION with @playwright/mcp"; \
    npm install -g "playwright@$PLAYWRIGHT_VERSION"; \
    npx --yes playwright install --with-deps "$BROWSER"; \
    chmod -R a+rX /ms-playwright; \
    npm cache clean --force; \
    node /tmp/verify-browser.js "$MCP_ROOT" "$BROWSER"

ENTRYPOINT ["playwright-mcp"]
