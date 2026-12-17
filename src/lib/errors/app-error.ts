import type { ErrorCode, FieldError } from "@/lib/http/envelope";

export class AppError extends Error {
  constructor(
    public readonly code: ErrorCode,
    message: string,
    public readonly status = 500,
    public readonly fieldErrors: FieldError[] = []
  ) {
    super(message);
    this.name = "AppError";
  }
}

export function safeErrorMessage(error: unknown): string {
  return error instanceof AppError ? error.message : "Terjadi kesalahan internal.";
}
