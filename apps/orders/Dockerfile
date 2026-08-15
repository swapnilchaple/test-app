FROM node:20-alpine
WORKDIR /app
# workspace manifests first (better layer caching)
COPY package.json package-lock.json* ./
COPY packages/shared/package.json ./packages/shared/package.json
COPY apps/orders/package.json ./apps/orders/package.json
RUN npm install --omit=dev
# source
COPY packages/shared ./packages/shared
COPY apps/orders ./apps/orders
WORKDIR /app/apps/orders
EXPOSE 3000
CMD ["node", "src/index.js"]