import { randomUUID } from "node:crypto";

const requestIdPattern = /^[A-Za-z0-9._:-]{1,120}$/;

export function requestIdFromHeaders(headers: Headers): string {
  const supplied = headers.get("x-request-id");
  return supplied && requestIdPattern.test(supplied) ? supplied : `req_${randomUUID()}`;
}

export function correlationIdFromHeaders(headers: Headers, requestId: string): string {
  const supplied = headers.get("x-correlation-id");
  return supplied && requestIdPattern.test(supplied) ? supplied : requestId;
}
