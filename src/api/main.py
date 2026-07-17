from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from src.api.routes import router
from src.api.middleware.logging import StructuredLoggingMiddleware
from src.api.middleware.errors import setup_exception_handlers

# Initialize FastAPI Application
app = FastAPI(
    title="Enterprise IPL Analytics Platform API",
    description="Backend API services supporting metrics, fantasy rankings, and data imports for the IPL platform.",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# Wire CORS Middlewares
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Wire Structured Logging Middlewares
app.add_middleware(StructuredLoggingMiddleware)

# Hook Centralized Exception Handlers
setup_exception_handlers(app)

# Include Router
app.include_router(router)


@app.get("/health", tags=["Status Summary"])
def health_check():
    """
    Service health check endpoint.
    """
    return {"status": "healthy", "service": "IPL Analytics API Gateway"}
