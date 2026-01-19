
FROM node:18-alpine

WORKDIR /app

# Installation des dépendances
RUN apk add --no-cache \
    python3 \
    make \
    g++ \
    postgresql-client

# Copie package.json
COPY package.json ./

# Installation des dépendances NPM
RUN npm install --only=production

# Copie du code source
COPY src ./src

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD node -e "require('http').get({host:'127.0.0.1', port:3000, path:'/health'}, (r) => { if (r.statusCode !== 200) throw new Error(r.statusCode) })"

CMD ["node", "src/server.js"]
