from typing import Any


class AppError(Exception):
    status_code = 400
    code = "bad_request"
    message = "Permintaan tidak valid"

    def __init__(self, message: str | None = None, details: Any = None) -> None:
        self.message = message or self.message
        self.details = details
        super().__init__(self.message)


class EmailAlreadyRegisteredError(AppError):
    status_code = 409
    code = "email_already_registered"
    message = "Email sudah terdaftar"


class InvalidCredentialsError(AppError):
    status_code = 401
    code = "invalid_credentials"
    message = "Email atau kata sandi salah"


class InvalidTokenError(AppError):
    status_code = 400
    code = "invalid_token"
    message = "Token tidak valid atau sudah kedaluwarsa"


class UnauthorizedError(AppError):
    status_code = 401
    code = "unauthorized"
    message = "Sesi tidak valid atau sudah berakhir"


class TooManyAttemptsError(AppError):
    status_code = 429
    code = "too_many_attempts"
    message = "Terlalu banyak percobaan, coba lagi nanti"


class NotFoundError(AppError):
    status_code = 404
    code = "not_found"
    message = "Data tidak ditemukan"


class ConflictError(AppError):
    status_code = 409
    code = "conflict"
    message = "Data bertentangan dengan kondisi saat ini"


class InsufficientStockError(ConflictError):
    code = "insufficient_stock"
    message = "Stok tidak mencukupi"


class OAuthNotConfiguredError(AppError):
    status_code = 503
    code = "oauth_not_configured"
    message = "Login Google belum dikonfigurasi"


class InvalidClientRequestIdError(AppError):
    status_code = 400
    code = "invalid_client_request_id"
    message = "X-Client-Request-Id tidak valid"
