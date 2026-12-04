"""Serve the built frontend alongside FastAPI in the deployment image."""

from fastapi.staticfiles import StaticFiles

from hexam.services.dataset_service import REPO_ROOT

from .main import app


app.mount("/", StaticFiles(directory=REPO_ROOT / "frontend" / "dist", html=True), name="frontend")
