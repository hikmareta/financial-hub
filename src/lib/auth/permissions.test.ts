import { describe, expect, it } from "vitest";
import { canReadFinancialPayload, hasPermission } from "@/lib/auth/permissions";

describe("server permission policy", () => {
  it("does not grant sensitive financial commands to Staff", () => {
    expect(hasPermission(["STAFF"], "transaction.verify")).toBe(false);
    expect(hasPermission(["STAFF"], "import.commit")).toBe(false);
    expect(hasPermission(["STAFF"], "fiscal_year.lock")).toBe(false);
    expect(hasPermission(["STAFF"], "correction.apply")).toBe(false);
  });

  it("does not grant finance payload access to System Administrator", () => {
    expect(canReadFinancialPayload(["SYSTEM_ADMINISTRATOR"])).toBe(false);
    expect(hasPermission(["SYSTEM_ADMINISTRATOR"], "dashboard.read")).toBe(false);
    expect(hasPermission(["SYSTEM_ADMINISTRATOR"], "audit.technical.read")).toBe(true);
  });

  it("keeps verification and import commit with Supervisor", () => {
    expect(hasPermission(["SUPERVISOR"], "transaction.verify")).toBe(true);
    expect(hasPermission(["SUPERVISOR"], "import.commit")).toBe(true);
    expect(hasPermission(["FINANCE_ADMIN"], "transaction.verify")).toBe(false);
    expect(hasPermission(["FINANCE_ADMIN"], "import.commit")).toBe(false);
  });
});
