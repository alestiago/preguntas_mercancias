import type {
  DocumentReference,
  Firestore,
  Query,
  Transaction,
} from "firebase-admin/firestore";

/** Reads one collection, inside a transaction when one is given. */
export class FirestoreReader {
  protected readonly db: Firestore;
  private readonly tx?: Transaction;
  constructor(db: Firestore, tx?: Transaction) {
    this.db = db;
    this.tx = tx;
  }

  protected getDocument(ref: DocumentReference) {
    return this.tx ? this.tx.get(ref) : ref.get();
  }

  protected getQuery(query: Query) {
    return this.tx ? this.tx.get(query) : query.get();
  }
}

/** Writes one collection. Writes only exist inside a transaction. */
export class FirestoreWriter {
  protected readonly db: Firestore;
  protected readonly tx: Transaction;
  constructor(db: Firestore, tx: Transaction) {
    this.db = db;
    this.tx = tx;
  }
}
