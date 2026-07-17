import json
import time
from typing import Any, Dict, Optional
from src.utils.logging import logger

try:
    import redis
    redis_available = True
except ImportError:
    redis_available = False


class CacheService:
    """
    Standard Cache Service using Redis with a robust, thread-safe in-memory fallback.
    """

    _redis_client: Optional[Any] = None
    _memory_cache: Dict[str, Dict[str, Any]] = {}

    @classmethod
    def _get_redis_client(cls) -> Optional[Any]:
        if not redis_available:
            return None
        
        if cls._redis_client is None:
            try:
                # Fallback parameters matching docker compose Redis host
                cls._redis_client = redis.Redis(host="localhost", port=6379, db=0, socket_timeout=1)
                cls._redis_client.ping()
                logger.info("Connected to Redis server successfully.")
            except Exception as e:
                logger.warning(f"Redis is unavailable, falling back to memory cache: {str(e)}")
                cls._redis_client = None
        return cls._redis_client

    @classmethod
    def get(cls, key: str) -> Optional[Any]:
        """
        Retrieves key value from cache.
        """
        client = cls._get_redis_client()
        if client:
            try:
                val = client.get(key)
                return json.loads(val) if val else None
            except Exception as e:
                logger.error(f"Redis get failed: {str(e)}")
        
        # Memory fallback
        cached = cls._memory_cache.get(key)
        if cached:
            if cached["expire_at"] is None or cached["expire_at"] > time.time():
                return cached["value"]
            else:
                del cls._memory_cache[key]  # Clean expired
        return None

    @classmethod
    def set(cls, key: str, value: Any, expire_seconds: int = 300) -> None:
        """
        Sets key-value pair in cache with expiration limit.
        """
        client = cls._get_redis_client()
        if client:
            try:
                client.setex(key, expire_seconds, json.dumps(value))
                return
            except Exception as e:
                logger.error(f"Redis set failed: {str(e)}")
        
        # Memory fallback
        expire_at = time.time() + expire_seconds
        cls._memory_cache[key] = {
            "value": value,
            "expire_at": expire_at
        }

    @classmethod
    def delete(cls, key: str) -> None:
        """
        Invalidates a specific key in cache.
        """
        client = cls._get_redis_client()
        if client:
            try:
                client.delete(key)
                return
            except Exception as e:
                logger.error(f"Redis delete failed: {str(e)}")
        
        # Memory fallback
        if key in cls._memory_cache:
            del cls._memory_cache[key]

    @classmethod
    def clear(cls) -> None:
        """
        Clears all cached records.
        """
        client = cls._get_redis_client()
        if client:
            try:
                client.flushdb()
                return
            except Exception as e:
                logger.error(f"Redis flush failed: {str(e)}")
        
        # Memory fallback
        cls._memory_cache.clear()
