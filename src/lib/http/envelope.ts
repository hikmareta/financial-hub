import { NextResponse } from "next/server";

export type FieldError = {
  field: string;
  message: string;
};

export type ErrorCode =
  | "AUTHENTICATION_REQUIRED"
  | "FORBIDDEN"
  | "VALIDATION_FAILED"
  | "INTERNAL_ERROR"
  | "SERVICE_UNAVAILABLE";

export function success<T>(data: T, requestId: string, asOf = new Date()): NextResponse {
  return NextResponse.json({
    data,
    meta: { request_id: requestId, as_of: asOf.toISOString() },
    error: null
  });
}

export function failure(
  status: number,
  requestId: string,
  code: ErrorCode,
  message: string,
  fieldErrors: FieldError[] = []
): NextResponse {
  return NextResponse.json(
    {
      data: null,
      meta: { request_id: requestId },
      error: { code, message, field_errors: fieldErrors }
    },
    { status }
  );
}

export function noStore(response: NextResponse): NextResponse {
  response.headers.set("Cache-Control", "no-store");
  return response;
}
