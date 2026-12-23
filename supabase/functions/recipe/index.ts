import postgres from "npm:postgres@3.4.5";
import { handle } from "./handler.ts";

const env = (name: string) => {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`${name} is not set`);
  return value;
};
const limit = (name: string, fallback: number) => Number(Deno.env.get(name)) || fallback;

const sql = postgres(env("SUPABASE_DB_URL"), { prepare: false, max: 1 });

Deno.serve((req) => {
  const ip = req.headers.get("x-forwarded-for")?.split(",")[0].trim() || "unknown";
  return handle(req, ip, {
    apiKey: Deno.env.get("RECIPE_ANTHROPIC_API_KEY") ?? "",
    model: Deno.env.get("RECIPE_MODEL") || "claude-sonnet-5-6",
    fetch,
    consume: async (client) => {
      const [row] = await sql`select recipe_private.consume(${client}, ${limit("RECIPE_CLIENT_DAILY_LIMIT", 20)}::int, ${limit("RECIPE_TOTAL_DAILY_LIMIT", 300)}::int) as ok`;
      return row.ok === true;
    },
  });
});
