# 09 · Demo Script (screen recording, about 6–8 minutes)

**Setup before recording:**
- `dart run tool/seed.dart`, so you start from clean demo data.
- Chrome with the admin panel open, signed out.
- Android emulator or phone with the APK installed, signed out.
- Put the two side by side if you can: the live updates are the highlight.

| Account | Email | Password |
|---|---|---|
| Admin | `admin@vegham.test` | `Admin@1234` |
| Active shop owner | `owner.active@vegham.test` | `Owner@1234` |
| Pending / rejected / deactivated | `owner.pending@` · `owner.rejected@` · `owner.inactive@` `vegham.test` | `Owner@1234` |

## 1. Intro (20 s)
"One Flutter codebase builds two apps: the admin panel on the web and the shop owner app on
Android. The backend is Supabase, and all the security rules live in the database."

## 2. Admin: login and dashboard (60 s)
1. Open the admin URL. Point out the branded boot screen and the login split layout. Sign in as admin.
2. **Dashboard:**
   - the 5 live stat cards: total, active, pending, rejected, products;
   - pending approvals with quick actions;
   - the shops-by-zone chart.
3. Click **Pending approvals**. It opens the shop list already filtered to pending.

## 3. Shop owner: register a new shop (90 s)
1. On the phone, tap **Create account** and sign up a new email (for example `demo1@vegham.test`,
   password `Demo@1234`).
2. The 4-step wizard:
   - **Owner:** try Continue empty to show validation, then fill it in.
   - **Shop:** name, category, address, **zone**.
   - **Photo & GPS:** take or pick a photo, then **Capture location** (allow the permission) and
     show the coordinates and "View on map".
   - **Review**, then **Submit**.
3. The phone moves to **Awaiting approval**.
4. **Point at the admin dashboard:** Pending and Total went up *live*, with no refresh.

## 4. Admin: review and approve (60 s)
1. Open the new shop from Pending:
   - every detail;
   - **Open in Maps**;
   - status badge;
   - no products yet.
2. Click **Approve**. **The phone switches into the app by itself** (realtime).
3. *Optional:* show **Reject** with a reason on another pending shop, then sign in as
   `owner.rejected@` on the phone to show the reason the owner sees.

## 5. Shop owner: products (90 s)
1. **Home:** shop card and product counts. Tap **Add product**:
   - fill the image, name, category, price and unit;
   - enter an offer price **higher** than the selling price to show the validation, then fix it;
   - fill quantity and description, then save.
2. Products list:
   - search;
   - the In stock / Out of stock segments;
   - flip the **availability switch**;
   - edit a product;
   - delete one (with confirmation).
3. **Point at the admin:** Total products on the dashboard and the shop's product list update live.

## 6. Admin: shop management (60 s)
1. **Shops list:**
   - filter by **category** and **zone**, then status;
   - search;
   - pagination;
   - resize the browser to show the table switching to cards and the sidebar to a drawer.
2. **Add shop:** the admin-created shop is approved and active immediately.
3. **Edit** a shop, then **Deactivate** the new demo shop.
4. **The phone moves to "Shop deactivated".** **Activate** it again, and the phone returns to the app.

## 7. Security in one minute (45 s)
1. Run `dart run tool/security_check.dart` in a terminal and show the passing checks.
2. Explain: "It signs in with the same public key the app ships with and tries to approve its
   own shop, read other shops, become admin, add products while pending, and write to another
   user's storage. The database refuses every one of these, not the UI."

## 8. Code and process (45 s)
1. Briefly show:
   - the repo structure;
   - `docs/` (architecture, ADRs, security, design system);
   - `CLAUDE.md`;
   - the green CI run.
2. "AI-assisted workflow: plan, then ADRs, then a sequential foundation, then parallel agent
   tracks for the two apps, then review and verification. It is documented in `08-ai-usage.md`."
