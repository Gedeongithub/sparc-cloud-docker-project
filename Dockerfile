# =====================
# Stage 1: Backend build
# =====================

FROM node:18 AS backend-build

WORKDIR /app/backend

COPY backend/package*.json ./

# Overriding instrution in .npmrc
RUN npm config set ignore-scripts false && npm install

COPY backend/src ./src

# ====================
# Stage 2: front-build
# ====================

FROM node:18-slim AS frontend-build

WORKDIR /app/client

# Now we copy wha tis necessary
COPY client/package*.json ./
RUN npm install

COPY client/ .

# Build the react client  now react app

RUN npm run build


# =========================================
# Stage 3 — Production (FINAL)
# =========================================
FROM node:18-slim AS final

WORKDIR /app

# Copy backend
COPY --from=backend-build /app/backend ./backend

# Copy frontend build INTO backend static folder
COPY --from=frontend-build /app/client/dist ./backend/src/static

WORKDIR /app/backend

EXPOSE 3000

CMD ["node", "src/index.js"]



# ============================
# ============================
# myNotes.txt
# ----------------------------

#> docker build --target dev -t backend-dev .
#> docker build --target prod -t backend-prod .
#> docker build --target final -t todo-app-prod .
#> docker run -p 3000:3000 todo-app-prod
# curl -X POST http://localhost:3000/api/items -H "Content-Type: application/json" -d "{\"name\":\"My first todo\",\"completed\":false}"