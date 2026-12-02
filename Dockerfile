FROM node:22-alpine
WORKDIR /app
COPY . .
RUN node --check app.js && node --check catalog.js && node --check server.cjs
ENV NODE_ENV=production
CMD ["node", "server.cjs"]
