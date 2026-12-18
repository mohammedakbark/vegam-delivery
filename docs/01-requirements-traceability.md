# 01 · Requirements Traceability

Every requirement in [`00-assessment-brief.md`](00-assessment-brief.md) is mapped here to where it is
implemented and how it is checked. Paths are relative to `lib/` unless stated otherwise.
**Checked by** refers to `test/…`, `tool/security_check.dart` (**SC**), or the manual E2E checklist
in `07-testing.md` (**E2E #n**).

## Module 1: Admin Panel (Flutter Web)

### Dashboard
| Requirement | Implementation | Checked by |
|---|---|---|
| Total registered shops | `admin_dashboard_stats()` RPC (migration 6) → `features/dashboard/…/widgets/stat_grid.dart` | `dashboard_page_test`, `dashboard_stats_test` |
| Active shops | Same RPC (`approved AND is_active`) | same |
| Pending approvals | Same RPC; also the pending list `pending_approvals_card.dart` | same, E2E #4 |
| Rejected shops | Same RPC | same |
| Total products | Same RPC | same, E2E #9 |
| Updates automatically | `core/network/realtime_watch.dart` (ADR-0006) → `dashboardStatsProvider` | E2E #4, #9 |

### Shop management
| Requirement | Implementation | Checked by |
|---|---|---|
| View all registered shops | `shops/presentation/admin/shops_list_page.dart` (table/cards, pagination) | `shops_list_page_test` |
| Add new shops | `shop_form_page.dart` → `ShopEditorController.create` → `createShop` (approved + active) | `shop_form_page_test`, `shop_admin_controllers_test` |
| Edit shop details | `shop_form_page.dart` (edit mode) → `ShopEditorController.edit` | `shop_admin_controllers_test` |
| Approve or reject registrations | `ShopActionsController.approve/reject`, `RejectReasonDialog`; enforced by `guard_shop_write()` | `shop_admin_controllers_test`, `reject_reason_dialog_test`, E2E #7, #12 |
| Activate or deactivate shops | `ShopActionsController.setActive` (confirm on deactivate) | `shop_detail_page_test`, E2E #10, #11 |
| Filter by category | `widgets/shops_filter_bar.dart` → `ShopFilter.category` → `.eq('category')` | `shops_list_page_test`, E2E #5 |
| Filter by delivery zone | same → `ShopFilter.zone` → `.eq('zone')` | same |
| View products listed by each shop | `shop_detail_page.dart` → `widgets/shop_products_card.dart` (live) | `shop_detail_page_test`, E2E #9 |

## Module 2: Shop Owner App (Android)

### Shop registration
| Requirement | Implementation | Checked by |
|---|---|---|
| Owner name, shop name, mobile, email | `shops/presentation/owner/registration/owner_details_step.dart`, `shop_details_step.dart`; `Validators` mirror the DB CHECKs | `owner_forms_test`, `validators_test` |
| Shop category | `shop_details_step.dart` (`ShopCategory`, 8 values; DB CHECK) | `owner_forms_test` |
| Shop address | `shop_details_step.dart` (10–300 chars) | `validators_test` |
| Delivery zone (1–6) | `shop_details_step.dart` (`DeliveryZone`; DB CHECK 1–6) | `validators_test` |
| Shop photo | `photo_location_step.dart` → `ImagePickerField` → `SupabaseImageRepository.upload` (camera/gallery, ≤ 5 MB, jpeg/png/webp) | `shop_registration_controller_test`, E2E #3 |
| GPS location | `photo_location_step.dart` → `LocationCaptureField` → `GeolocatorLocationRepository` (permission states) | E2E #3, #6 |
| Pending until admin approval | DB trigger forces `pending` + inactive; shop router sends owner to `shop_status_page.dart` | SC "owner cannot approve", E2E #3, #7 |

### Product management
| Requirement | Implementation | Checked by |
|---|---|---|
| Name, image, category, selling price, offer price, unit, quantity, description | `products/presentation/owner/product_form_view.dart` + `ProductFormController`; DB CHECKs (offer ≤ selling) | `owner_forms_test`, `product_form_controller_test`, SC "offer > selling" |
| Edit or delete products | `product_item_actions.dart` (edit, confirmed delete + image cleanup) | `product_form_controller_test`, E2E #9 |
| Mark available / out of stock | Inline switch → `ProductActionsController.setAvailability` | `product_form_controller_test`, E2E #9 |
| Only approved shops manage products | Router (UX) + RLS product policies (`approved AND is_active`) | SC "products while pending/deactivated" |

## Technical requirements
| Requirement | Implementation | Checked by |
|---|---|---|
| User authentication | Supabase Auth email/password: `features/auth/**`, `AuthController`, keystore session storage on mobile | E2E #1, #13, #14 |
| Role-based access | `profiles.role` (server-assigned), `is_admin()`, RLS; router role gates (UX) | SC (all denials), E2E #13, #14 |
| Real database | Supabase Postgres, 7 versioned migrations (`supabase/migrations/`) | `db push`, seed |
| Dashboard updates automatically | Realtime → debounced refetch (ADR-0006) | E2E #4, #9 |
| Responsive UI | `core/design_system/components/layout/responsive.dart`, `AdminShell` (sidebar → drawer), table → cards | E2E #15 |
| Input validation | `core/utils/validators.dart` ⇄ DB CHECK constraints | `validators_test`, `owner_forms_test`, `shop_form_page_test` |
| Secure data access | RLS on every table, guard trigger, storage folder policies, admin-only RPC, anon revoked (`docs/04-security.md`) | `tool/security_check.dart` |

## Submission
| Item | Where |
|---|---|
| APK (shop owner app) | GitHub Release [`v1.0.0`](https://github.com/mohammedakbark/vegam-delivery/releases/tag/v1.0.0), asset `vegham-shop-v1.0.0.apk` |
| Admin web link | https://vegam-delivery.web.app (Firebase Hosting) |
| GitHub repository | https://github.com/mohammedakbark/vegam-delivery |
| Test logins | README → Test credentials |
| Screen recording | Recorded by the developer following `09-demo-script.md`; sent to the reviewers directly, not hosted in the repo |
| Technologies and AI tools | README → Tech stack; `08-ai-usage.md` |
