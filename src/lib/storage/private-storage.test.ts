import { describe, expect, it, beforeEach } from "vitest";
import { assertCleanScan, createPrivateStorage } from "@/lib/storage/private-storage";
import { resetConfigForTests } from "@/lib/config/env";

describe("private storage abstraction", () => {
  beforeEach(() => {
    process.env.APP_ENV = "test";
    process.env.APP_URL = "http://localhost:3000";
    process.env.DATABASE_URL = "postgresql://test:test@localhost:5432/test";
    process.env.SESSION_SECRET = "a-test-secret-that-is-longer-than-thirty-two-characters";
    process.env.STORAGE_DRIVER = "memory";
    process.env.STORAGE_ROOT = "./storage/test";
    process.env.LOG_LEVEL = "silent";
    process.env.LOG_REDACTION_MODE = "strict";
    resetConfigForTests();
  });

  it("stores an object under a non-public opaque key and starts quarantined", async () => {
    const storage = createPrivateStorage();
    const stored = await storage.put({
      environment: "test",
      documentId: "doc-1",
      versionId: "version-1",
      content: new TextEncoder().encode("private evidence"),
      mimeType: "text/plain"
    });
    expect(stored.objectKey).not.toContain("doc-1");
    expect(stored.scanStatus).toBe("QUARANTINED");
    await expect(storage.get(stored.objectKey)).resolves.toEqual(Buffer.from("private evidence"));
    expect(() => storage.publicUrl(stored.objectKey)).toThrow("does not expose public URLs");
    expect(() => assertCleanScan(stored.scanStatus)).toThrow("CLEAN");
  });
});
