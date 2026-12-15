import { createServer } from "./app.js";

const server = await createServer();
await server.listen({
  host: process.env.HOST ?? "127.0.0.1",
  port: Number(process.env.PORT ?? 8080),
});
