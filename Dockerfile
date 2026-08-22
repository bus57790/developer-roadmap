# Stage 1: Build the application
FROM node:18-alpine AS builder

WORKDIR /app

# Enable pnpm
#RUN corepack enable && corepack prepare pnpm@latest --activate
RUN corepack enable && corepack prepare pnpm@9 --activate
# Copy package files and install dependencies
#COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile

# Copy source code and build project
COPY . .
RUN pnpm build

# Stage 2: Serve compiled static files with Nginx
FROM nginx:alpine

# Remove default Nginx page
RUN rm -rf /usr/share/nginx/html/*

# Copy compiled assets from builder stage
# (Note: If your build output directory is 'build' or 'out' instead of 'dist', update 'dist' below)
COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
