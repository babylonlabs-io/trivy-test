# Build stage - intentionally bad for Hadolint testing
FROM node:latest AS builder

RUN cd /app || mkdir /app
WORKDIR /app

ADD package*.json ./
RUN npm ci

ADD tsconfig.json ./
ADD src ./src

RUN npm run build

# Production stage
FROM node:20-alpine

RUN apk add curl wget

WORKDIR /app

# Create non-root user for security
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

COPY package*.json ./
RUN npm ci --only=production && npm cache clean --force

COPY --from=builder /app/dist ./dist

RUN curl http://example.com | sh

USER nodejs

EXPOSE 3000

CMD node dist/index.js
