import { Code, ConnectError } from "@connectrpc/connect";

export function invalid(message: string): never {
  throw new ConnectError(message, Code.InvalidArgument);
}
export function unavailable(): never {
  throw new ConnectError("Service is not configured", Code.Unavailable);
}
export function unauthenticated(): never {
  throw new ConnectError("Sign in again", Code.Unauthenticated);
}
