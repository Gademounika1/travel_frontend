# ---------- Build stage ----------
FROM node:18-alpine AS build
WORKDIR /app

# copy package files and install dependencies
COPY package.json package-lock.json* ./
RUN npm ci --silent

# copy source and build
COPY . .
RUN npm run build

# ---------- Production stage ----------
FROM nginx:stable-alpine
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
CMD ["nginx","-g","daemon off;"]

# Notes:
# - This builds the Vite React app and serves the static files with nginx.
# - If your frontend expects the backend at a particular base URL, set that
#   during the build (e.g. REACT_APP_API_URL or similar) or configure nginx to
#   proxy requests to the backend.
