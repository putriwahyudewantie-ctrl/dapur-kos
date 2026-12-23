from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.api.router import api_router
from app.core.exceptions import AppError

app = FastAPI(title="Dapur Kos API")

# DEV ONLY — HAPUS / BATASI SEBELUM FINAL: allow_origins=["*"] membuka API
# ke semua origin browser. Web bukan target produksi; jangan rilis dengan ini.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.exception_handler(AppError)
async def app_error_handler(request: Request, exc: AppError) -> JSONResponse:
    headers = None
    if isinstance(exc.details, dict) and "retry_after" in exc.details:
        headers = {"Retry-After": str(exc.details["retry_after"])}
    return JSONResponse(
        status_code=exc.status_code,
        content={
            "error": {
                "code": exc.code,
                "message": exc.message,
                "details": exc.details,
            }
        },
        headers=headers,
    )


app.include_router(api_router)


@app.get("/")
def read_root():
    return {"status": "ok", "message": "FastAPI + uv siap"}


@app.get("/health")
def health():
    return {"status": "ok"}
