import asyncio
import time

def log_time(node_name):
    def decorator(func):
        if asyncio.iscoroutinefunction(func):
            async def wrapper(*args, **kwargs):
                start = time.time()
                result = await func(*args, **kwargs)
                print(f"[{node_name}] {time.time() - start:.2f}s")
                return result
        else:
            def wrapper(*args, **kwargs):
                start = time.time()
                result = func(*args, **kwargs)
                print(f"[{node_name}] {time.time() - start:.2f}s")
                return result
        return wrapper
    return decorator
