# ---- build ----
FROM node:26-alpine AS build
WORKDIR /app
COPY package.json package-lock.json .npmrc* ./
RUN npm ci --no-audit --no-fund
COPY . .
RUN npm run build

# ---- serve ----
# nginx 공식 mainline 이미지(버전 고정)를 nginx 사용자(101)로 8080 에서 실행. 쓰기는 /tmp 만 (k8s 에서 emptyDir)
FROM nginx:1.31.11-alpine
COPY nginx-main.conf /etc/nginx/nginx.conf
COPY security-headers.conf /etc/nginx/security-headers.conf
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
USER 101
EXPOSE 8080
ENTRYPOINT []
CMD ["nginx", "-g", "daemon off;"]
