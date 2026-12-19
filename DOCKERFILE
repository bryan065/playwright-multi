ARG PLAYWRIGHT_IMAGE=mcr.microsoft.com/playwright:latest
FROM ${PLAYWRIGHT_IMAGE}

ENV NPM_CONFIG_UPDATE_NOTIFIER=false

# Install the MCP server package globally on top of the Playwright browser image
RUN npm install -g @playwright/mcp@latest && npm cache clean --force

ENTRYPOINT ["playwright-mcp"]
