FROM node:22-bookworm-slim

ARG BROWSER=firefox
ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright
ENV npm_config_update_notifier=false

WORKDIR /app

# Install only the requested browser engine and its Linux OS dependencies
RUN case "$BROWSER" in \
      firefox|webkit|chromium) ;; \
      *) echo "Unsupported BROWSER=$BROWSER" && exit 1 ;; \
    esac \
    && npx -y @playwright/mcp@latest --help >/dev/null 2>&1 || true \
    && npx -y playwright@latest install --with-deps "$BROWSER" \
    && chmod -R a+rX /ms-playwright

ENTRYPOINT ["npx", "-y", "@playwright/mcp@latest"]
