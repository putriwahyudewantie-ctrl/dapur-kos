# Dapur Kos API

## Menyiapkan database

```powershell
uv sync
uv run alembic upgrade head
uv run python -m app.seed
```

Jalankan migrasi sebelum seed. Seed bersifat idempoten dan hanya mengisi katalog bersama: bahan, alias, konversi satuan, dan resep. Seed tidak membuat akun atau data pengguna. Buat akun melalui `POST /auth/register`, lalu gunakan bearer token hasil login untuk endpoint domain.

## API domain

Semua endpoint domain memerlukan `Authorization: Bearer <token>`.

| Area | Endpoint |
| --- | --- |
| Bahan katalog | `GET /ingredients?q=...` (mengembalikan `available_units` hasil konversi) |
| Stok | `GET/POST /pantry`, `PATCH/DELETE /pantry/{item_id}` |
| Resep | `GET /recipes`, `GET /recipes/recommendations`, `GET /recipes/{recipe_id}` |
| Favorit | `GET /recipes/favorites`, `PUT/DELETE /recipes/{recipe_id}/favorite`, `GET /recipes/featured` |
| Rencana | `POST /meal-plans/preview`, `GET/POST /meal-plans`, `GET/PUT/DELETE /meal-plans/{plan_id}` (`status`: `active` \| `draft`) |
| Catatan masak | `GET/POST /cooked-logs`, `POST /cooked-logs/{log_id}/undo` |
| Profil | `GET/PATCH /users/me` |

`POST /meal-plans/preview` hanya mensimulasikan stok. Stok berkurang ketika catatan masak dibuat dan kembali melalui endpoint undo yang idempoten.

Seluruh data pribadi dibatasi ke akun pada bearer token; client tidak mengirim `user_id`. Endpoint katalog bahan dapat dipakai untuk mencari bahan bersama. Akun, stok, rencana, favorit, dan catatan masak dibuat lewat alur aplikasi setelah registrasi.
