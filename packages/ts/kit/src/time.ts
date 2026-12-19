// Durations in milliseconds, the unit of `Date.now()`.
export const second = 1000;
export const minute = 60 * second;
export const hour = 60 * minute;
export const day = 24 * hour;

/** The current time in Unix milliseconds. Replace it in tests. */
export type Clock = () => number;

export const systemClock: Clock = () => Date.now();

/** Whether `value` can be a time in Unix milliseconds. */
export function isUnixMillis(value: number) {
  return Number.isSafeInteger(value) && value >= 0;
}
