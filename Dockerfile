ARG PLAYWRIGHT_IMAGE=mcr.microsoft.com/playwright:latest
FROM ${PLAYWRIGHT_IMAGE}

ARG BROWSER=firefox
ENV NPM_CONFIG_UPDATE_NOTIFIER=false
ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright

# Validate requested browser engine, install MCP server + matching playwright CLI,
# and install only that single browser binary and its OS dependencies.
RUN case "$BROWSER" in \
      firefox|webkit|chromium) ;; \
      *) echo "Unsupported BROWSER=$BROWSER" && exit 1 ;; \
    esac \
    && npm install -g @playwright/mcp@latest playwright@latest \
    && npx --yes playwright install --with-deps "$BROWSER" \
    && chmod -R a+rX /ms-playwright \
    && npm cache clean --force

ENTRYPOINT ["playwright-mcp"]
