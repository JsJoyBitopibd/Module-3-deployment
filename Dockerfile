# ---------------------------------------------------------------
# Dockerfile for the Module-3 Node.js / Express app
# Builds a small, production-ready image that listens on port 5000
# ---------------------------------------------------------------

# 1) Base image: official Node.js 22 (LTS) on Alpine Linux (very small)
FROM node:22-alpine

# 2) Run Node in production mode and tell the app which port to use
ENV NODE_ENV=production \
    PORT=5000

# 3) All following commands run inside /app in the container
WORKDIR /app

# 4) Copy only the dependency files first (better layer caching)
COPY package.json package-lock.json ./

# 5) Install only runtime dependencies (no mocha/chai test tools)
RUN npm ci --omit=dev && npm cache clean --force

# 6) Copy the application source code, owned by the non-root "node" user
COPY --chown=node:node src ./src

# 7) Do not run as root inside the container (security best practice)
USER node

# 8) Document the port the app listens on
EXPOSE 5000

# 9) Let Docker check that the app is healthy (calls the /api route)
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD wget -qO- http://localhost:5000/api || exit 1

# 10) Start the Express server
CMD ["node", "src/server.js"]
