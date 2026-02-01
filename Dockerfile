# Aristoi Platform - SvelteKit Application
#
# Multi-stage Docker build for production deployment.
#
# Design constraints:
# - Node 20 LTS for stability
# - Alpine for small image size
# - Non-root user for security
# - Single command to build and run

# ==========================================================================
# Base Stage
# ==========================================================================
FROM node:20-alpine AS base

WORKDIR /app

# Install dependencies needed for native builds
RUN apk add --no-cache libc6-compat

# ==========================================================================
# Dependencies Stage
# ==========================================================================
FROM base AS deps

# Copy package files
COPY package*.json ./

# Install all dependencies (including devDependencies for build)
RUN npm ci

# ==========================================================================
# Build Stage
# ==========================================================================
FROM base AS builder

WORKDIR /app

# Copy dependencies from deps stage
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Build the application
RUN npm run build

# Prune dev dependencies after build
RUN npm prune --production

# ==========================================================================
# Production Stage
# ==========================================================================
FROM node:20-alpine AS runner

WORKDIR /app

ENV NODE_ENV=production
ENV PORT=3000
ENV HOST=0.0.0.0

# Create non-root user for security
RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 aristoi

# Copy built application from builder
COPY --from=builder --chown=aristoi:nodejs /app/build ./build
COPY --from=builder --chown=aristoi:nodejs /app/node_modules ./node_modules
COPY --from=builder --chown=aristoi:nodejs /app/package.json ./

USER aristoi

EXPOSE 3000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:3000/ || exit 1

# Start the application
CMD ["node", "build"]
