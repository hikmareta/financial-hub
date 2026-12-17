import { NextResponse } from "next/server";
import { requestIdFromHeaders } from "@/lib/http/request-context";
import { noStore } from "@/lib/http/envelope";

export const dynamic = "force-dynamic";

export function GET(request: Request) {
  const requestId = requestIdFromHeaders(request.headers);
  return noStore(
    NextResponse.json({
      data: { status: "ok" },
      meta: { request_id: requestId },
      error: null
    })
  );
}
