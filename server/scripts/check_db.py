import asyncio
import os
from pathlib import Path

from sqlalchemy import text
from sqlalchemy.ext.asyncio import create_async_engine

env_file = Path(__file__).resolve().parent.parent / ".env"
for line in env_file.read_text(encoding="utf-8").splitlines():
    if line.startswith("DATABASE_URL="):
        os.environ.setdefault("DATABASE_URL", line.split("=", 1)[1].strip().strip("'\""))

url = os.environ["DATABASE_URL"].replace("postgresql://", "postgresql+asyncpg://", 1)
url = url.replace("sslmode=", "ssl=").replace("&channel_binding=require", "")


async def main() -> None:
    engine = create_async_engine(url, connect_args={"statement_cache_size": 0})
    async with engine.connect() as conn:
        result = await conn.execute(text("select current_database(), version()"))
        print(result.one())
    await engine.dispose()


asyncio.run(main())
