/** Names and descriptions go out in every language: the app switches language without a new request. */
export interface Text3 { ar: string; en: string; ckb: string }
export interface Catalog {
  station: { bookingsPaused: boolean; hours: { weekday: number; opensMin: number; closesMin: number }[] };
  vehicleClasses: { code: string; name: Text3 }[];
  services: {
    id: string; icon: string; name: Text3; description: Text3;
    /** Only classes the manager has priced. A missing class cannot be booked. */
    prices: Record<string, { price: number; durationMin: number }>;
  }[];
}

type Row = Record<string, string | number | null>;
const text3 = (row: Row, field: string): Text3 => ({
  ar: String(row[`${field}_ar`]), en: String(row[`${field}_en`]), ckb: String(row[`${field}_ckb`]),
});

export async function readCatalog(db: D1Database): Promise<Catalog> {
  const [station, hours, classes, services, prices] = await db.batch<Row>([
    db.prepare("SELECT bookings_paused FROM station WHERE id = 1"),
    db.prepare("SELECT weekday, opens_min, closes_min FROM working_hours WHERE is_open = 1 ORDER BY weekday"),
    db.prepare("SELECT code, name_ar, name_en, name_ckb FROM vehicle_classes ORDER BY position"),
    db.prepare(`SELECT id, icon, name_ar, name_en, name_ckb, description_ar, description_en, description_ckb
                FROM services WHERE is_active = 1 ORDER BY position`),
    db.prepare(`SELECT p.service_id, p.class_code, p.price, p.duration_min FROM service_prices p
                JOIN services s ON s.id = p.service_id WHERE s.is_active = 1`),
  ]);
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
    })),
  };
}
