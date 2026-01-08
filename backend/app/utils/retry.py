"""
Retry logic for handling transient failures in external API calls.
Implements exponential backoff with configurable delays.
"""

import asyncio
import logging
from typing import Callable, Any, TypeVar, Awaitable

logger = logging.getLogger(__name__)

T = TypeVar("T")


async def retry_with_backoff(
    func: Callable[..., Awaitable[T]],
    max_retries: int = 3,
    base_delay: float = 1.0,
    *args,
    **kwargs,
) -> T:
    """
    Execute an async function with exponential backoff retry logic.
    
    On failure, waits for: base_delay, base_delay*2, base_delay*4, etc.
    
    Args:
        func: Async function to execute
        max_retries: Maximum number of retry attempts (default 3)
        base_delay: Initial delay in seconds between retries (default 1.0)
        *args: Positional arguments to pass to func
        **kwargs: Keyword arguments to pass to func
    
    Returns:
        Result from func if successful
    
    Raises:
        Exception: Last exception from func if all retries fail
    """
    last_exception = None
    
    for attempt in range(1, max_retries + 1):
        try:
            logger.debug(f"Attempt {attempt}/{max_retries} for {func.__name__}")
            result = await func(*args, **kwargs)
            
            if attempt > 1:
                logger.info(f"✅ {func.__name__} succeeded on attempt {attempt}")
            
            return result
            
        except Exception as e:
            last_exception = e
            
            if attempt >= max_retries:
                logger.error(
                    f"❌ {func.__name__} failed after {max_retries} attempts: {str(e)}"
                )
                break
            
            # Calculate delay: base_delay * (2 ^ (attempt - 1))
            delay = base_delay * (2 ** (attempt - 1))
            logger.warning(
                f"⚠️  {func.__name__} attempt {attempt} failed: {type(e).__name__}. "
                f"Retrying in {delay:.1f}s... ({max_retries - attempt} retries left)"
            )
            
            await asyncio.sleep(delay)
    
    # All retries exhausted
    if last_exception:
        raise last_exception
    else:
        raise RuntimeError(f"{func.__name__} failed for unknown reason")
