# ── Fase 1: build ─────────────────────────────────────────────────────────────
FROM node:20-alpine AS build
WORKDIR /app

# Copia os ficheiros de dependências primeiro (cache do Docker)
COPY package*.json ./
RUN npm ci --silent

COPY . .

# Variáveis VITE_* são incorporadas no bundle em tempo de build (não runtime)
# Por isso passam como ARG (argumentos de build) e não como ENV
ARG VITE_API_URL=http://localhost:8080
ARG VITE_SUPABASE_URL
ARG VITE_SUPABASE_ANON_KEY
ENV VITE_API_URL=$VITE_API_URL
ENV VITE_SUPABASE_URL=$VITE_SUPABASE_URL
ENV VITE_SUPABASE_ANON_KEY=$VITE_SUPABASE_ANON_KEY

RUN npm run build

# ── Fase 2: servir com Nginx ───────────────────────────────────────────────────
FROM nginx:alpine
COPY --from=build /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
