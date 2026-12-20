import asyncio
from sqlalchemy import text
from app.core.db import get_engine

async def main() -> None:
    engine = get_engine()
    async with engine.connect() as conn:
        result = await conn.execute(text("select current_database(), version()"))
        database, version = result.one()
        print("database:", database)
        print("server:", version.split(",")[0])
    await engine.dispose()


if __name__ == "__main__":
    asyncio.run(main())
