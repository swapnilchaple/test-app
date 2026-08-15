FROM node:20-alpine
WORKDIR /app
COPY package.json package-lock.json* ./
COPY packages/shared/package.json ./packages/shared/package.json
COPY apps/gateway/package.json ./apps/gateway/package.json
RUN npm install --omit=dev
COPY packages/shared ./packages/shared
COPY apps/gateway ./apps/gateway
WORKDIR /app/apps/gateway
EXPOSE 8080
CMD ["node", "src/index.js"]