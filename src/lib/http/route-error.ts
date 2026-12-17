import { ZodError } from "zod";
import { AppError } from "@/lib/errors/app-error";
import { failure } from "@/lib/http/envelope";
import { createLogger } from "@/lib/logging/logger";

export function routeError(error: unknown, requestId: string, route: string) {
  const logger = createLogger({ request_id: requestId, route, module: "http" });

  if (error instanceof AppError) {
    logger.warn("request_rejected", { error_code: error.code, status_code: error.status, result: "denied" });
    return failure(error.status, requestId, error.code, error.message, error.fieldErrors);
  }

  if (error instanceof ZodError) {
    logger.warn("request_validation_failed", { error_code: "VALIDATION_FAILED", status_code: 400, result: "denied" });
    return failure(
      400,
      requestId,
      "VALIDATION_FAILED",
      "Input tidak valid.",
      error.issues.map((issue) => ({ field: issue.path.join("."), message: issue.message }))
    );
  }

  logger.error("request_failed", { error_code: "INTERNAL_ERROR", status_code: 500, result: "error" });
  return failure(500, requestId, "INTERNAL_ERROR", "Terjadi kesalahan internal.");
}
