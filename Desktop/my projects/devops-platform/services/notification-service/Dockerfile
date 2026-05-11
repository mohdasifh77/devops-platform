FROM node:20-alpine
RUN addgroup -g 1001 -S nodejs && adduser -S appuser -u 1001
WORKDIR /app
COPY package.json ./
RUN npm install --omit=dev
COPY --chown=appuser:nodejs . .
USER appuser
EXPOSE 8003
HEALTHCHECK --interval=30s --timeout=5s CMD wget -qO- http://localhost:8003/health || exit 1
CMD ["node", "src/server.js"]
