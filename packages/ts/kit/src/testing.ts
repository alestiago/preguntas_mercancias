import type { Clock } from "./time.ts";

/** A clock that moves only when a test moves it. */
export class FakeClock {
  /** The current time in Unix milliseconds. Assign to jump to another time. */
  time: number;

  constructor(start: number) {
    this.time = start;
  }

  /** Pass this wherever a `Clock` is expected. */
  readonly now: Clock = () => this.time;

  advance(milliseconds: number) {
    this.time += milliseconds;
  }
}
