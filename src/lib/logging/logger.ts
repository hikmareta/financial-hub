import { getConfig } from "@/lib/config/env";

type LogLevel = "silent" | "error" | "warn" | "info" | "debug";
type LogContext = Record<string, unknown>;

const sensitiveKey = /(password|secret|token|cookie|authorization|object.?key|document.?content|financial.?payload|raw.?body)/i;
const allowedKeys = new Set([
  "request_id",
  "correlation_id",
  "actor_id",
  "role_code",
  "action",
  "route",
  "module",
  "result",
  "error_code",
  "entity_type",
  "entity_id",
  "latency_ms",
  "status_code",
  "batch_id",
  "job_id"
]);

const rank: Record<LogLevel, number> = { silent: 99, error: 0, warn: 1, info: 2, debug: 3 };

function redactValue(key: string, value: unknown): unknown {
  if (sensitiveKey.test(key)) return "[REDACTED]";
  if (typeof value === "string" && value.length > 256) return `${value.slice(0, 256)}…`;
  if (Array.isArray(value)) return value.map((item) => redactValue(key, item));
  if (value && typeof value === "object") return redactContext(value as LogContext);
  return value;
}

export function redactContext(context: LogContext): LogContext {
  return Object.fromEntries(
    Object.entries(context)
      .filter(([key]) => allowedKeys.has(key) || sensitiveKey.test(key))
      .map(([key, value]) => [key, redactValue(key, value)])
  );
}

export function createLogger(base: LogContext = {}) {
  const config = getConfig();
  const write = (level: Exclude<LogLevel, "silent">, message: string, context: LogContext) => {
    if (rank[level] > rank[config.LOG_LEVEL]) return;
    const record = {
      timestamp: new Date().toISOString(),
      level,
      message,
      ...redactContext({ ...base, ...context })
    };
    const line = JSON.stringify(record);
    if (level === "error") console.error(line);
    else if (level === "warn") console.warn(line);
    else console.log(line);
  };

  return {
    error: (message: string, context: LogContext = {}) => write("error", message, context),
    warn: (message: string, context: LogContext = {}) => write("warn", message, context),
    info: (message: string, context: LogContext = {}) => write("info", message, context),
    debug: (message: string, context: LogContext = {}) => write("debug", message, context)
  };
}
