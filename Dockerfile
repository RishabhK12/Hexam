FROM node:24-bookworm-slim AS frontend-build
WORKDIR /build

COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci
COPY frontend/ ./
RUN npm run build

FROM python:3.12-slim-bookworm
WORKDIR /app
ENV PYTHONUNBUFFERED=1 HEXAM_SOLVER_WORKERS=1

COPY backend/pyproject.toml ./backend/
COPY backend/hexam/ ./backend/hexam/
RUN python -m pip install --no-cache-dir -e ./backend 'ortools==9.15.6755'

COPY data/fall2026/ ./data/fall2026/
COPY --from=frontend-build /build/dist/ ./frontend/dist/

USER 65534:65534
EXPOSE 8000
CMD ["sh", "-c", "exec python -m uvicorn hexam.api.production:app --host 0.0.0.0 --port \"${PORT:-8000}\" --workers 1"]
