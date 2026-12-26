# IronLedger — Stok Otomasyon ve Envanter Takip Mimarisi

> Bu belge, **IronLedger** uygulamasının sistem mimarisini, veri modelini, güvenlik (RLS) ilkelerini ve otomasyon kurallarını tanımlar.
>
> - **Figma ER Diyagramı (FigJam):** [IronLedger Veritabani ER Diyagrami](https://www.figma.com/board/kFltW9ljlGnqWWV5hNikX8)
> - **Supabase Şeması:** `supabase/migrations/202612260001_initial_schema.sql`
> - **Örnek Veri (Seed):** `supabase/seed.sql`

---

## 1. Mimari İlkeler

1. **Çok Kiracılı (Multi-Tenant) İzolasyon:** Tüm iş tabloları `org_id` ile izole edilir; Postgres Row-Level Security (RLS) ile kullanıcı sadece kendi firmasının verilerini görebilir ve düzenleyebilir.
2. **Atomik Stok Hareketleri:** Stok bakiyesi (`stock_levels`) doğrudan arayüzden rastgele güncellenmez; her giriş (`in`), çıkış (`out`), transfer (`transfer`) ve sayım düzeltmesi (`adjustment`) `record_stock_movement` fonksiyonu ile tek transaction içinde işlenir ve `stock_movements` tablosuna değiştirilemez (append-only) denetim kaydı bırakır.
3. **Otomatik Uyarı ve Yeniden Sipariş (Automation Engine):** Stok miktarı `reorder_point` altına düştüğünde otomatik olarak `stock_alerts` kaydı açılır (`low_stock` / `out_of_stock`), miktar tekrar eşiğin üstüne çıktığında uyarı otomatik olarak `resolved` durumuna geçer.
4. **Çift Çalışma Modu (Dual-Mode Persistence):**
   - **Canlı Supabase Modu:** `.env` içinde `VITE_SUPABASE_URL` ve `VITE_SUPABASE_ANON_KEY` (veya publishable key) tanımlıysa uygulama doğrudan Supabase Postgres + Auth katmanına bağlanır.
   - **Yerel Demo Modu:** Ortam değişkenleri henüz tanımlı değilse aynı `InventoryRepository` arayüzü üzerinden `localStorage` kalıcılığına sahip eksiksiz bir demo motoruyla çalışır.

---

## 2. Katmanlı Klasör Yapısı

```text
├── ARCHITECTURE.md                  # Mimari dokümantasyon
├── supabase/
│   ├── migrations/
│   │   └── 202612260001_initial_schema.sql
│   └── seed.sql
└── src/
    ├── main.tsx                     # Uygulama giriş noktası
    ├── index.css                    # Tasarım tokenları ve Tailwind v4 stilleri
    ├── App.tsx                      # Ana yerleşim, gezinme ve görünüm orkestrasyonu
    ├── types/
    │   └── inventory.ts             # Domain tipleri ve durum enumları
    ├── lib/
    │   ├── supabase.ts              # Supabase istemci başlatma ve mod algılama
    │   ├── format.ts                # Para, tarih, sayı ve CSV dışa aktarım yardımcıları
    │   └── automation.ts            # Kritik stok, yeniden sipariş önerisi ve KPI hesapları
    ├── data/
    │   ├── seedData.ts              # Yerel demo modu için gerçekçi başlangıç verileri
    │   └── inventoryStore.ts        # Repository + state + localStorage + Supabase senkronu
    └── components/
        ├── Sidebar.tsx              # Kurumsal kenar menüsü ve mod göstergesi
        ├── TopBar.tsx               # Arama, hızlı aksiyonlar ve uyarı sayacı
        ├── DashboardView.tsx        # Yönetici özeti, KPI kartları, grafikler ve kritik uyarılar
        ├── ProductsView.tsx         # Ürün kataloğu, filtreleme, ekleme/düzenleme, CSV dışa aktarım
        ├── MovementsView.tsx        # Stok giriş/çıkış/transfer formu ve denetim günlüğü
        ├── PurchaseOrdersView.tsx   # Satın alma siparişleri, otomatik taslak oluşturma, mal kabul
        ├── AlertsView.tsx           # Otomatik stok uyarıları ve çözüm yönetimi
        ├── WarehousesView.tsx       # Depo yönetimi, kapasite/değer dağılımı ve tedarikçi dizini
        ├── SettingsView.tsx         # Supabase bağlantı rehberi, otomasyon eşikleri ve veri sıfırlama
        └── Modal.tsx                # Yeniden kullanılabilir erişilebilir modal bileşeni
```

---

## 3. Güvenlik (Supabase RLS & Postgres Best Practices)

- **RLS Zorunluluğu:** `public` şemasındaki tüm tablolarda `ALTER TABLE ... ENABLE ROW LEVEL SECURITY;` aktiftir.
- **Role Scoping:** Politikalar deprecated `auth.role()` yerine doğrudan `TO authenticated` ile yazılır ve her zaman `org_id` üyelik kontrolü (`private.current_org_id()`) içerir.
- **UPDATE Güvenliği:** Tüm `UPDATE` politikalarında hem `USING` hem `WITH CHECK` tanımlanır.
- **Authorization Metadata:** Rol bilgisi kullanıcı tarafından değiştirilebilen `user_metadata` yerine `profiles` tablosunda ve/veya `app_metadata` üzerinde tutulur.
- **Güvenli View:** Raporlama view'ları `WITH (security_invoker = true)` ile oluşturulur.
- **İndeks Stratejisi:** Tüm foreign key sütunları, sık filtrelenen `sku`, `barcode`, `movement_type`, `status` ve `created_at` alanları için B-tree ve kısmi indeksler tanımlanır.

---

## 4. Veritabanı Tabloları

| Tablo | Görev |
| --- | --- |
| `organizations` | Firma / kiracı kaydı |
| `profiles` | Kullanıcı profili ve rolü (`admin`, `manager`, `staff`) |
| `warehouses` | Fiziksel depolar ve şubeler |
| `categories` | Ürün kategorileri |
| `suppliers` | Tedarikçiler ve temin süreleri (`lead_time_days`) |
| `products` | SKU, barkod, maliyet/satış fiyatı, yeniden sipariş noktası, emniyet stoğu |
| `stock_levels` | Ürün x Depo bazlı anlık stok ve rezerve miktarı |
| `stock_movements` | Değiştirilemez stok hareket defteri (`in`, `out`, `transfer`, `adjustment`) |
| `purchase_orders` | Satın alma sipariş başlıkları |
| `purchase_order_items` | Satın alma sipariş satırları |
| `stock_alerts` | Otomasyon motorunun ürettiği kritik stok uyarıları |

---

## 5. Eklenti Kullanım Durumu

- **Figma (FigJam):** Veritabanı ER diyagramı canlı olarak oluşturuldu.
- **Supabase:** Production-ready SQL migration, RLS politikaları, atomik PL/pgSQL fonksiyonu, trigger'lar, seed script ve frontend `@supabase/supabase-js` entegrasyonu hazırlandı.
- **Mobbin:** MCP ücretsiz planda kısıtlı olduğu için arama çağrısı reddedildi (ücretli plan gerekiyor); arayüz mimarisi doğrudan endüstri standardı B2B SaaS / ERP dashboard desenleriyle inşa edildi.
