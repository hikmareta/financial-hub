import { prisma } from "@/lib/db/prisma";

const expectedTables = [
  "users",
  "sessions",
  "fiscal_years",
  "budget_dimensions",
  "budget_lines",
  "transactions",
  "realization_summaries",
  "commitments",
  "import_batches",
  "documents",
  "correction_requests",
  "audit_events"
] as const;

async function main() {
  const missing: string[] = [];
  for (const table of expectedTables) {
    const result = await prisma.$queryRaw<{ exists: boolean }[]>`
      SELECT to_regclass(${`public.${table}`}) IS NOT NULL AS exists
    `;
    if (!result[0]?.exists) missing.push(table);
  }

  const migrationCount = await prisma.$queryRaw<{ count: bigint }[]>`
    SELECT COUNT(*)::bigint AS count FROM "_prisma_migrations"
  `;

  if (missing.length > 0 || !migrationCount[0] || migrationCount[0].count < 1n) {
    throw new Error(`Database verification failed. Missing tables: ${missing.join(", ") || "none"}.`);
  }

  console.log(
    JSON.stringify({
      status: "ok",
      migration_count: Number(migrationCount[0].count),
      checked_tables: expectedTables.length
    })
  );
}

main()
  .catch((error: unknown) => {
    console.error(error instanceof Error ? error.message : "Database verification failed.");
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
