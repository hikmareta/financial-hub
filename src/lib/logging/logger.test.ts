import { describe, expect, it } from "vitest";
import { redactContext } from "@/lib/logging/logger";

describe("structured logging redaction", () => {
  it("keeps correlation metadata and removes sensitive payload", () => {
    const result = redactContext({
      request_id: "req_test",
      action: "login",
      password: "do-not-log",
      session_token: "do-not-log",
      financial_payload: { amount: "100.00" },
      route: "/api/v1/auth/login"
    });
    expect(result).toEqual({
      request_id: "req_test",
      action: "login",
      password: "[REDACTED]",
      session_token: "[REDACTED]",
      financial_payload: "[REDACTED]",
      route: "/api/v1/auth/login"
    });
  });
});
