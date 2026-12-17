export const rolePermissions = {
  STAFF: new Set([
    "dashboard.read",
    "budget.read",
    "fiscal_year.read",
    "transaction.read",
    "transaction.create",
    "transaction.edit_own",
    "transaction.submit",
    "summary.read",
    "commitment.read",
    "document.upload",
    "report.read",
    "report.export",
    "correction.request",
    "audit.financial.read"
  ]),
  FINANCE_ADMIN: new Set([
    "dashboard.read",
    "budget.read",
    "budget.dimension.manage",
    "budget.manage",
    "budget.revision.create",
    "opening_balance.manage",
    "fiscal_year.read",
    "transaction.read",
    "transaction.create",
    "transaction.edit_own",
    "transaction.edit_returned",
    "transaction.submit",
    "transaction.review",
    "transaction.reverse",
    "summary.read",
    "summary.manage",
    "commitment.read",
    "commitment.create",
    "commitment.adjust",
    "import.create",
    "import.read",
    "import.map",
    "import.validate",
    "reconciliation.run",
    "document.upload",
    "document.read",
    "document.download",
    "report.read",
    "report.export",
    "correction.request",
    "audit.financial.read"
  ]),
  SUPERVISOR: new Set([
    "dashboard.read",
    "budget.read",
    "budget.dimension.manage",
    "budget.manage",
    "budget.revision.create",
    "opening_balance.manage",
    "fiscal_year.read",
    "fiscal_year.activate",
    "fiscal_year.close",
    "fiscal_year.lock",
    "fiscal_year.reopen",
    "transaction.read",
    "transaction.review",
    "transaction.verify",
    "transaction.return",
    "transaction.reverse",
    "summary.read",
    "summary.manage",
    "commitment.read",
    "commitment.verify",
    "commitment.adjust",
    "commitment.fulfill",
    "commitment.release",
    "import.read",
    "import.confirm",
    "import.commit",
    "reconciliation.exception.approve",
    "document.read",
    "document.download",
    "report.read",
    "report.export",
    "correction.authorize",
    "correction.apply",
    "audit.financial.read",
    "audit.technical.read",
    "break_glass.review"
  ]),
  SYSTEM_ADMINISTRATOR: new Set([
    "admin.identity.manage",
    "admin.permission.manage",
    "system.configuration.manage",
    "break_glass.request",
    "break_glass.review",
    "audit.technical.read"
  ])
} as const;

export type RoleCode = keyof typeof rolePermissions;
export type PermissionCode = string;

export function hasPermission(roles: readonly string[], permission: PermissionCode): boolean {
  return roles.some((role) => role in rolePermissions && rolePermissions[role as RoleCode].has(permission));
}

export function canReadFinancialPayload(roles: readonly string[]): boolean {
  return roles.some((role) => ["STAFF", "FINANCE_ADMIN", "SUPERVISOR"].includes(role));
}
