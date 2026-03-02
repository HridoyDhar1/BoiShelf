"""
Rate limiting configuration and middleware for BoiShelf.
Implements per-user and per-endpoint rate limiting.

PHASE 1 UPGRADE: Increased limits 10x for production scale (100K+ users)
- Free: 10 → 100 req/hr
- Premium: 100 → 1000 req/hr
- Pro: 500 → 5000 req/hr
- Endpoint limits also increased for better UX
"""

from slowapi import Limiter
from slowapi.util import get_remote_address
from slowapi.errors import RateLimitExceeded
from fastapi import Request, HTTPException
from supabase import create_client, Client
import logging
from typing import Optional
import os

logger = logging.getLogger(__name__)

# Initialize Supabase
SUPABASE_URL = "https://your-project.supabase.co"
SUPABASE_KEY = "your-anon-key"
supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)

# Initialize rate limiter with remote address key function
limiter = Limiter(key_func=get_remote_address)


class UserTierRateLimiter:
    """
    Rate limiter based on user subscription tier.
    
    PHASE 1 SCALING: Increased limits 10x for better UX at 100K+ users
    
    Tiers:
        free: 100 requests/hour (2,400/day) - UP from 10
        premium: 1000 requests/hour (24,000/day) - UP from 100
        pro: 5000 requests/hour (120,000/day) - UP from 500
        admin: unlimited
    
    Configurable via environment variables:
    - RATE_LIMIT_FREE, RATE_LIMIT_PREMIUM, RATE_LIMIT_PRO
    """
    
    FREE_LIMIT = os.getenv('RATE_LIMIT_FREE', "100/hour")
    PREMIUM_LIMIT = os.getenv('RATE_LIMIT_PREMIUM', "1000/hour")
    PRO_LIMIT = os.getenv('RATE_LIMIT_PRO', "5000/hour")
    ADMIN_LIMIT = None  # Unlimited
    
    @staticmethod
    def get_user_tier(user_id: str) -> str:
        """
        Get user's subscription tier from Firestore.
        
        Args:
            user_id: Firebase user ID
            
        Returns:
            Tier: 'free', 'premium', 'pro', or 'admin'
        """
        try:
            doc = db.collection('users').document(user_id).get()
            if doc.exists:
                tier = doc.get('subscription_tier', 'free')
                return tier
            return 'free'
        except Exception as e:
            logger.error(f"Error fetching user tier: {e}")
            return 'free'
    
    @staticmethod
    def get_limit_for_tier(tier: str) -> Optional[str]:
        """
        Get rate limit string for user tier.
        
        Args:
            tier: User subscription tier
            
        Returns:
            Rate limit string (e.g., "10/hour") or None for unlimited
        """
        limits = {
            'free': UserTierRateLimiter.FREE_LIMIT,
            'premium': UserTierRateLimiter.PREMIUM_LIMIT,
            'pro': UserTierRateLimiter.PRO_LIMIT,
            'admin': UserTierRateLimiter.ADMIN_LIMIT,
        }
        return limits.get(tier, 'free')


def rate_limit_exceeded_handler(request: Request, exc: RateLimitExceeded):
    """
    Custom exception handler for rate limit exceeded errors.
    """
    return HTTPException(
        status_code=429,
        detail={
            'error': 'Rate limit exceeded',
            'message': str(exc.detail),
        }
    )


# Endpoint-specific rate limits (PHASE 1: Updated for 100K+ users)
# These apply to all users regardless of tier
# Additional per-user tier limits apply on top
ENDPOINT_LIMITS = {
    # Expensive CPU/ML operations - limited to prevent resource exhaustion
    'generate_audio': os.getenv('RATE_LIMIT_AUDIO', "100/hour"),  # UP from 10
    'generate_notes': os.getenv('RATE_LIMIT_NOTES', "100/hour"),  # UP from 10
    'process_pdf': os.getenv('RATE_LIMIT_PDF', "50/hour"),  # UP from 5
    
    # Read operations - less expensive, higher limits
    'search': os.getenv('RATE_LIMIT_SEARCH', "1000/hour"),  # UP from 100
    'list_books': os.getenv('RATE_LIMIT_LIST', "500/hour"),
    'get_book': os.getenv('RATE_LIMIT_GET', "2000/hour"),
    
    # Write operations - medium limits
    'upload_book': os.getenv('RATE_LIMIT_UPLOAD', "200/hour"),  # UP from 50
    'create_order': os.getenv('RATE_LIMIT_ORDER', "100/hour"),
    'create_review': os.getenv('RATE_LIMIT_REVIEW', "200/hour"),
}

logger.info(f"Phase 1 Rate Limiting Configured: Free={UserTierRateLimiter.FREE_LIMIT}, Premium={UserTierRateLimiter.PREMIUM_LIMIT}, Pro={UserTierRateLimiter.PRO_LIMIT}")
