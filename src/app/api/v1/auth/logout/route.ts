import { getCurrentSession, clearSessionCookies, requireCsrf, revokeSession } from "@/lib/auth/session";
import { AppError } from "@/lib/errors/app-error";
import { noStore, success } from "@/lib/http/envelope";
import { routeError } from "@/lib/http/route-error";
import { requestIdFromHeaders } from "@/lib/http/request-context";

export const dynamic = "force-dynamic";

export async function POST(request: Request) {
  const requestId = requestIdFromHeaders(request.headers);
  try {
    const session = await getCurrentSession();
    if (!session) throw new AppError("AUTHENTICATION_REQUIRED", "Autentikasi diperlukan.", 401);
    await requireCsrf(session, request.headers.get("x-csrf-token") ?? undefined);
    await revokeSession(session.id);
    await clearSessionCookies();
    return noStore(success({ logged_out: true }, requestId));
  } catch (error) {
    return noStore(routeError(error, requestId, "/api/v1/auth/logout"));
  }
}
