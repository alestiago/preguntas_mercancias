import type { Stores } from "@repasar/firebase-client";
import { systemClock, type Clock } from "@repasar/ts-kit";

/** A repository over the Firestore stores, with a clock that tests replace. */
export abstract class StoreRepository {
  protected readonly stores: Stores;
  protected readonly clock: Clock;

  constructor(stores: Stores, clock: Clock = systemClock) {
    this.stores = stores;
    this.clock = clock;
  }
}
