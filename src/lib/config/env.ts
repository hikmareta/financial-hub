import { z } from "zod";

const environmentSchema = z.object({
  NODE_ENV: z.enum(["development", "test", "production"]).default("development"),
  APP_ENV: z.enum(["development", "test", "staging", "production"]).optional(),
  APP_URL: z.string().url(),
  DATABASE_URL: z.string().min(1),
  SESSION_SECRET: z.string().min(32),
  SESSION_TTL_SECONDS: z.coerce.number().int().min(300).max(86400).default(28800),
  STORAGE_DRIVER: z.enum(["local", "memory"]).default("local"),
  STORAGE_ROOT: z.string().min(1).default("./storage/private"),
  MAX_UPLOAD_BYTES: z.coerce.number().int().positive().max(1073741824).default(10485760),
  LOG_LEVEL: z.enum(["silent", "error", "warn", "info", "debug"]).default("info"),
  LOG_REDACTION_MODE: z.enum(["strict", "standard"]).default("strict")
});

export type EnvironmentConfig = z.infer<typeof environmentSchema> & {
  appEnv: "development" | "test" | "staging" | "production";
};

const unsafeSecrets = new Set([
  "replace-with-at-least-32-random-characters",
  "change-me",
  "secret",
  "password"
]);

export function parseEnvironment(input: NodeJS.ProcessEnv = process.env): EnvironmentConfig {
  const parsed = environmentSchema.parse(input);
  const appEnv = parsed.APP_ENV ?? (parsed.NODE_ENV === "production" ? "production" : parsed.NODE_ENV);

  if (unsafeSecrets.has(parsed.SESSION_SECRET.toLowerCase())) {
    throw new Error("SESSION_SECRET must be a generated secret, not a placeholder.");
  }

  if (appEnv === "production" && parsed.STORAGE_DRIVER === "memory") {
    throw new Error("Memory storage is not allowed in production.");
  }

  if (appEnv === "production" && parsed.STORAGE_ROOT.startsWith(".")) {
    throw new Error("Production storage must use an explicit private storage path.");
  }

  return { ...parsed, appEnv };
}

let cachedConfig: EnvironmentConfig | undefined;

export function getConfig(): EnvironmentConfig {
  cachedConfig ??= parseEnvironment();
  return cachedConfig;
}

export function resetConfigForTests(): void {
  cachedConfig = undefined;
}
