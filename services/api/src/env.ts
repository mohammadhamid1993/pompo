export interface Env {
  DB: D1Database;
  MEDIA: R2Bucket;
  /** Comma-separated web origins that may call the API from a browser. */
  ALLOWED_ORIGINS: string;
}
