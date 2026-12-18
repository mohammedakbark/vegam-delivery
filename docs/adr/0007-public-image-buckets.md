# ADR-0007: Public-read image buckets with owner-scoped writes

- **Status:** Accepted · 2026-12-18

## Context
Shop photos and product images are shown in both apps. In a delivery marketplace these images are
public anyway (customers see them).

## Decision
- Buckets `shop-photos` and `product-images` are **public-read**.
- **Writes** are limited by storage policies: only under `{auth.uid()}/…` (admins anywhere).
- The bucket allows only `image/jpeg`, `image/png` and `image/webp`, up to **5 MB**.
- Object names are random UUIDs, so they can't be enumerated. Images are resized to ≤1280 px on the client.

## Consequences
- ✅ Simple `<img>` URLs that cache well (`cached_network_image`).
- ⚠️ Anyone with an image URL can view that image. Acceptable for catalogue images. Private
  documents (e.g. KYC) would go in a private bucket with signed URLs.
