import { describe, expect, it } from "vitest";
import { parseEnvironment } from "@/lib/config/env";

const base = {
  NODE_ENV: "test",
  APP_ENV: "test",
  APP_URL: "http://localhost:3000",
  DATABASE_URL: "postgresql://test:test@localhost:5432/test",
  SESSION_SECRET: "a-test-secret-that-is-longer-than-thirty-two-characters",
  STORAGE_DRIVER: "memory",
  STORAGE_ROOT: "./storage/test",
  LOG_LEVEL: "silent",
  LOG_REDACTION_MODE: "strict"
} as const;

describe("environment validation", () => {
  it("accepts an explicit non-production test configuration", () => {
    expect(parseEnvironment(base).appEnv).toBe("test");
  });

  it("rejects placeholder session secrets", () => {
    expect(() => parseEnvironment({ ...base, SESSION_SECRET: "replace-with-at-least-32-random-characters" })).toThrow(
      "generated secret"
    );
  });

  it("rejects memory storage in production", () => {
    expect(() =>
      parseEnvironment({
        ...base,
        NODE_ENV: "production",
        APP_ENV: "production",
        STORAGE_DRIVER: "memory"
      })
    ).toThrow("not allowed in production");
  });
});
