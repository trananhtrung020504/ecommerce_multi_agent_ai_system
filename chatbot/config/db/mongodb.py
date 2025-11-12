import os
import logging
from dotenv import load_dotenv
from motor.motor_asyncio import AsyncIOMotorClient
from pymongo.errors import ServerSelectionTimeoutError

load_dotenv()

logger = logging.getLogger(__name__)


def get_database():
    """Get MongoDB database instance with async motor client."""
    try:
        uri = os.getenv("MONGO_URI")
        db_name = os.getenv("DB_NAME")

        if not uri or not db_name:
            raise ValueError("MONGO_URI and DB_NAME must be set in environment")

        client = AsyncIOMotorClient(uri, serverSelectionTimeoutMS=10000)
        logger.info(f" MongoDB connected successfully to {db_name}")
        return client[db_name]
    except ServerSelectionTimeoutError as e:
        logger.error(f" MongoDB connection timeout: {e}")
        raise
    except ValueError as e:
        logger.error(f" MongoDB configuration error: {e}")
        raise


