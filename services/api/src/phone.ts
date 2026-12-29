/** Arabic (٠-٩) and Persian/Kurdish (۰-۹) digits to Latin. */
export const latinDigits = (text: string): string =>
  text.replace(/[٠-٩۰-۹]/g, (d) => String(d.charCodeAt(0) & 0xf));

/** Any usual way of writing an Iraqi mobile number, as +9647XXXXXXXXX. Null when it is not one. */
export function normalizePhone(input: string): string | null {
  const compact = latinDigits(input).replace(/[\s\-().\u200e\u200f\u202a-\u202e\u2066-\u2069]/g, "");
  const match = /^(?:\+964|00964|964)?0?(7\d{9})$/.exec(compact);
  return match ? `+964${match[1]}` : null;
}
