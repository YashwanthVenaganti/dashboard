# ---------- Builder stage ----------
FROM node:20-slim AS builder

WORKDIR /app

# Fix OpenSSL / npm TLS issue
ENV NODE_OPTIONS=--openssl-legacy-provider
ENV NPM_CONFIG_STRICT_SSL=false

COPY package.json package-lock.json* ./
RUN npm install --legacy-peer-deps --no-audit --no-fund

COPY . .
RUN npm run build

# ---------- Runtime stage ----------
FROM node:20-slim

WORKDIR /app

ENV NODE_OPTIONS=--openssl-legacy-provider
ENV HUSKY=0
ENV CI=true

COPY --from=builder /app/dist ./dist
COPY package.json package-lock.json* ./

RUN npm install --omit=dev --ignore-scripts --legacy-peer-deps --no-audit --no-fund

EXPOSE 5173

CMD ["npx", "vite", "preview", "--host", "--port", "5173"]
