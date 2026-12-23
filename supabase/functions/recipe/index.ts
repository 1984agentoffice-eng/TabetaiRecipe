import postgres from "npm:postgres@3.4.5";
import { handle } from "./handler.ts";

const env = (name: string) => {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`${name} is not set`);
  return value;
};
const limit = (name: string, fallback: number) => Number(Deno.env.get(name)) || fallback;

const sql = postgres(env("SUPABASE_DB_URL"), { prepare: false, max: 1 });
const deps = {
  apiKey: env("ANTHROPIC_API_KEY"),
  model: Deno.env.get("RECIPE_MODEL") || "claude-sonnet-5-6",
  fetch,
  consume: async (client: string) => {
    const [row] = await sql`select recipe_private.consume(${client}, ${limit("CLIENT_DAILY_LIMIT", 20)}::int, ${limit("TOTAL_DAILY_LIMIT", 300)}::int) as ok`;
    return row.ok === true;
  },
};

/** IPアドレスは保存せず、秘密の値と日付を混ぜたハッシュだけを回数制限に使う。 */
async function clientHash(req: Request): Promise<string> {
  const ip = req.headers.get("x-forwarded-for")?.split(",")[0].trim() || "unknown";
  const day = new Date().toISOString().slice(0, 10);
  const bytes = new TextEncoder().encode(`${env("HASH_SECRET")}|${day}|${ip}`);
  const digest = new Uint8Array(await crypto.subtle.digest("SHA-256", bytes));
  return Array.from(digest, (b) => b.toString(16).padStart(2, "0")).join("");
}

Deno.serve(async (req) => handle(req, await clientHash(req), deps));
