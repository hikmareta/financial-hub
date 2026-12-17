import { getConfig } from "@/lib/config/env";
import { checkDatabase } from "@/lib/db/prisma";
import { createPrivateStorage } from "@/lib/storage/private-storage";
import { failure, noStore, success } from "@/lib/http/envelope";
import { requestIdFromHeaders } from "@/lib/http/request-context";

export const dynamic = "force-dynamic";

export async function GET(request: Request) {
  const requestId = requestIdFromHeaders(request.headers);
  try {
    getConfig();
    const [database, storage] = await Promise.all([checkDatabase(), createPrivateStorage().health()]);
    if (!database || !storage) {
      return noStore(
        failure(503, requestId, "SERVICE_UNAVAILABLE", "Layanan belum siap.", [])
      );
    }
    return noStore(success({ status: "ready", database: "ok", storage: "ok" }, requestId));
  } catch {
    return noStore(failure(503, requestId, "SERVICE_UNAVAILABLE", "Layanan belum siap.", []));
  }
}
