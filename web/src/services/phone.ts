/** US phone: store digits only (10 digits). Display as (555) 123-4567. */

const US_PHONE_LENGTH = 10;

/** Strip to digits only, max 10 (for storage and input). */
export function normalizePhoneDigits(value: string): string {
  return (value ?? '').replace(/\D/g, '').slice(0, US_PHONE_LENGTH);
}

/** Format digits for display. Empty string if no digits. */
export function formatUSPhone(digits: string): string {
  const d = normalizePhoneDigits(digits);
  if (d.length === 0) return '';
  if (d.length <= 3) return `(${d}`;
  if (d.length <= 6) return `(${d.slice(0, 3)}) ${d.slice(3)}`;
  return `(${d.slice(0, 3)}) ${d.slice(3, 6)}-${d.slice(6)}`;
}

/** True when empty or exactly 10 digits. */
export function isValidUSPhone(digits: string): boolean {
  const d = normalizePhoneDigits(digits);
  return d.length === 0 || d.length === US_PHONE_LENGTH;
}

export const US_PHONE_PLACEHOLDER = '(555) 123-4567 - Required for text notification only';
