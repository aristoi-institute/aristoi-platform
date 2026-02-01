# Aristoi Platform - Application Dockerfile
#
# This is a placeholder. It will be updated when we choose a web framework.
# Current status: demonstrates intent, does not run
#
# The Playtest Aesthetic: This file is honest about being unfinished.
# It's here to show the shape of what's coming.

# ==========================================================================
# Base Stage
# ==========================================================================
FROM node:20-alpine AS base

WORKDIR /app

# Install dependencies needed for builds
RUN apk add --no-cache libc6-compat

# ==========================================================================
# Dependencies Stage
# ==========================================================================
FROM base AS deps

# Copy package files
COPY package*.json ./
# COPY pnpm-lock.yaml ./  # Uncomment when we have one

# Install dependencies
# RUN npm ci
# or
# RUN pnpm install --frozen-lockfile

# ==========================================================================
# Build Stage
# ==========================================================================
FROM base AS builder

WORKDIR /app

# Copy dependencies
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Build the application
# RUN npm run build
# or
# RUN pnpm build

# ==========================================================================
# Production Stage
# ==========================================================================
FROM base AS runner

WORKDIR /app

ENV NODE_ENV=production

# Create non-root user for security
RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 aristoi
USER aristoi

# Copy built application
# COPY --from=builder /app/dist ./dist
# COPY --from=builder /app/node_modules ./node_modules

EXPOSE 3000

# Start the application
# CMD ["node", "dist/index.js"]
# or for a framework like SvelteKit/Next.js:
# CMD ["npm", "start"]

# ==========================================================================
# Placeholder Command
# ==========================================================================
# Until we have a real application, this just prints a message
CMD ["echo", "Aristoi Platform - placeholder. Framework choice pending."]
