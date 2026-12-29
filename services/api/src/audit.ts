/** Who changed what, written in the same transaction as the change. The table refuses edits. */
export const audit = (db: D1Database, actor: string, action: string, entity: string, id: string,
  more: { reason?: string; before?: unknown; after?: unknown } = {}) =>
  db.prepare("INSERT INTO audit_log (actor_id, action, entity, entity_id, reason, before_json, after_json) VALUES (?, ?, ?, ?, ?, ?, ?)")
    .bind(actor, action, entity, id, more.reason ?? null,
      more.before === undefined ? null : JSON.stringify(more.before), more.after === undefined ? null : JSON.stringify(more.after));
