import json
import time
from fastapi import Request, Response
from starlette.middleware.base import BaseHTTPMiddleware
from src.utils.logging import logger


class StructuredLoggingMiddleware(BaseHTTPMiddleware):
    """
    Middleware that captures request/response telemetry, records execution times,
    and formats structured JSON logs.
    """

    async def dispatch(self, request: Request, call_next) -> Response:
        start_time = time.time()
        
        # Extract headers or credentials
        client_host = request.client.host if request.client else "unknown"
        method = request.method
        url_path = request.url.path
        
        response = await call_next(request)
        
        duration = time.time() - start_time
        status_code = response.status_code
        
        log_payload = {
            "timestamp": time.strftime('%Y-%m-%d %H:%M:%S'),
            "client_host": client_host,
            "method": method,
            "path": url_path,
            "status_code": status_code,
            "duration_ms": round(duration * 1000, 2)
        }
        
        # Structured log
        logger.info(json.dumps(log_payload))
        
        # Audit logs for state-changing operations
        if method in ["POST", "PUT", "DELETE", "PATCH"]:
            audit_payload = {
                "audit": True,
                "user": request.headers.get("X-User", "anonymous"),
                "method": method,
                "path": url_path,
                "status_code": status_code,
                "timestamp": log_payload["timestamp"]
            }
            logger.warning(f"AUDIT_LOG: {json.dumps(audit_payload)}")
            
        return response
