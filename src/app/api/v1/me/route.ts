import { requireActor } from "@/lib/auth/actor";
import { routeError } from "@/lib/http/route-error";
import { requestIdFromHeaders } from "@/lib/http/request-context";
import { noStore, success } from "@/lib/http/envelope";

export const dynamic = "force-dynamic";

export async function GET(request: Request) {
  const requestId = requestIdFromHeaders(request.headers);
  try {
    const actor = await requireActor();
    return noStore(
      success(
        {
          id: actor.userId,
          username: actor.username,
          roles: actor.roles
        },
        requestId
      )
    );
  } catch (error) {
    return noStore(routeError(error, requestId, "/api/v1/me"));
  }
}
