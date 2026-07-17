import re
from fastapi import HTTPException, status
from src.utils.logging import logger


class CopilotSecurity:
    """
    Handles prompt injection scanning, sanitizes database query inputs,
    and masks sensitive data.
    """

    INJECTION_PATTERNS = [
        r"ignore previous instructions",
        r"ignore system prompt",
        r"system override",
        r"system instructions override",
        r"drop\s+table",
        r"delete\s+from",
        r"truncate\s+table",
        r"alter\s+table",
        r"insert\s+into",
        r"update\s+set"
    ]

    @classmethod
    def validate_and_sanitize(cls, prompt: str) -> str:
        """
        Validates input for prompt injections. Raises HTTPException 400 if blocked.
        """
        p_lower = prompt.lower()
        for pattern in cls.INJECTION_PATTERNS:
            if re.search(pattern, p_lower):
                logger.warning(f"Blocked potential prompt injection/SQL modification pattern: {pattern}")
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail="Blocked: Input contains unauthorized command strings or security bypass text."
                )
        return prompt.strip()

    @staticmethod
    def mask_sensitive_data(text: str) -> str:
        """
        Masks common patterns (passwords, emails).
        """
        # Mask emails
        text = re.sub(r'[\w\.-]+@[\w\.-]+\.\w+', '[EMAIL_MASKED]', text)
        
        # Mask authorization headers/bearer tokens in text if logs get piped
        text = re.sub(r'bearer\s+[\w\.-]+', 'bearer [TOKEN_MASKED]', text, flags=re.IGNORECASE)
        
        return text
