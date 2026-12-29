import { readOffers } from "./promotions";
import { INCLUDES } from "./sales";

/** Names and descriptions go out in every language: the app switches language without a new request. */
export interface Text3 { ar: string; en: string; ckb: string }
export interface Catalog {
  station: { bookingsPaused: boolean; hours: { weekday: number; opensMin: number; closesMin: number }[] };
  vehicleClasses: { code: string; name: Text3 }[];
  services: {
    id: string; icon: string; name: Text3; description: Text3;
    /** Only classes the manager has priced. A missing class cannot be booked. */
    prices: Record<string, { price: number; durationMin: number }>;
    /** Services this one already contains: they cannot be booked together. */
    includes: string[];
    /** Whether it earns a loyalty stamp and can be the free wash. */
    isWash: boolean;
    imageIds: string[];
  }[];
  /** Applied by themselves. Coupons are not here. */
  offers: Awaited<ReturnType<typeof readOffers>>;
}

type Row = Record<string, string | number | null>;
export const text3 = (row: Row, field: string): Text3 => ({
  ar: String(row[`${field}_ar`]), en: String(row[`${field}_en`]), ckb: String(row[`${field}_ckb`]),
});

export async function readCatalog(db: D1Database): Promise<Catalog> {
  const [[station, hours, classes, services, prices, pictures], offers] = await Promise.all([db.batch<Row>([
    db.prepare("SELECT bookings_paused FROM station WHERE id = 1"),
    db.prepare("SELECT weekday, opens_min, closes_min FROM working_hours WHERE is_open = 1 ORDER BY weekday"),
    db.prepare("SELECT code, name_ar, name_en, name_ckb FROM vehicle_classes ORDER BY position"),
    db.prepare(`SELECT id, icon, name_ar, name_en, name_ckb, description_ar, description_en, description_ckb, is_wash
                FROM services WHERE is_active = 1 ORDER BY position`),
    db.prepare(`SELECT p.service_id, p.class_code, p.price, p.duration_min FROM service_prices p
                JOIN services s ON s.id = p.service_id WHERE s.is_active = 1`),
    db.prepare("SELECT service_id, media_id FROM service_media ORDER BY position"),
  ]), readOffers(db)]);
  return {
    station: {
      bookingsPaused: station!.results[0]?.bookings_paused === 1,
      hours: hours!.results.map((h) => ({
        weekday: Number(h.weekday), opensMin: Number(h.opens_min), closesMin: Number(h.closes_min),
      })),
    },
    vehicleClasses: classes!.results.map((c) => ({ code: String(c.code), name: text3(c, "name") })),
    services: services!.results.map((s) => ({
      id: String(s.id), icon: String(s.icon), name: text3(s, "name"), description: text3(s, "description"),
      prices: Object.fromEntries(prices!.results.filter((p) => p.service_id === s.id)
        .map((p) => [String(p.class_code), { price: Number(p.price), durationMin: Number(p.duration_min) }])),
      includes: INCLUDES[String(s.id)] ?? [], isWash: s.is_wash === 1,
      imageIds: pictures!.results.filter((p) => p.service_id === s.id).map((p) => String(p.media_id)),
    })),
    offers,
  };
}

export interface Product {
  id: string; name: Text3; description: Text3; category: string; price: number; stock: number; imageId: string | null;
}
export async function readProducts(db: D1Database): Promise<Product[]> {
  const { results } = await db.prepare("SELECT * FROM products WHERE is_active = 1 ORDER BY category, name_ar LIMIT 500").all<Row>();
  return results.map((p) => ({
    id: String(p.id), name: text3(p, "name"), description: text3(p, "description"), category: String(p.category),
    price: Number(p.price), stock: Number(p.stock), imageId: p.image_id === null ? null : String(p.image_id),
  }));
}
