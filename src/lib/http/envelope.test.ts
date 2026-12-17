import { describe, expect, it } from "vitest";
import { failure } from "@/lib/http/envelope";

describe("API envelope", () => {
  it("returns a safe, request-correlated error shape", async () => {
    const response = failure(401, "req_test", "AUTHENTICATION_REQUIRED", "Autentikasi diperlukan.");
    expect(response.status).toBe(401);
    await expect(response.json()).resolves.toEqual({
      data: null,
      meta: { request_id: "req_test" },
      error: {
        code: "AUTHENTICATION_REQUIRED",
        message: "Autentikasi diperlukan.",
        field_errors: []
      }
    });
  });
});
