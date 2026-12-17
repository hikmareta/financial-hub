import { createHash, createHmac, randomBytes } from "node:crypto";
import { cookies } from "next/headers";
import { getConfig } from "@/lib/config/env";
import { prisma } from "@/lib/db/prisma";
import { AppError } from "@/lib/errors/app-error";

export const SESSION_COOKIE = "fh_session";
export const CSRF_COOKIE = "fh_csrf";

function digest(value: string): string {
  return createHash("sha256").update(value).digest("hex");
}

function csrfDigest(value: string): string {
  return createHmac("sha256", getConfig().SESSION_SECRET).update(value).digest("hex");
}

export function hashCsrfToken(token: string): string {
  return csrfDigest(token);
}

export function hashSessionToken(token: string): string {
  return digest(token);
}

export async function createSession(userId: string) {
  const config = getConfig();
  const rawToken = randomBytes(32).toString("base64url");
  const csrfToken = randomBytes(32).toString("base64url");
  const expiresAt = new Date(Date.now() + config.SESSION_TTL_SECONDS * 1000);

  const session = await prisma.session.create({
    data: {
      userId,
      tokenHash: digest(rawToken),
      csrfTokenHash: csrfDigest(csrfToken),
      expiresAt
    },
    select: { id: true, expiresAt: true }
  });

  const cookieStore = await cookies();
  const cookieOptions = {
    httpOnly: true,
    secure: config.appEnv === "production" || config.appEnv === "staging",
    sameSite: "strict" as const,
    path: "/",
    expires: expiresAt
  };
  cookieStore.set(SESSION_COOKIE, rawToken, cookieOptions);
  cookieStore.set(CSRF_COOKIE, csrfToken, {
    ...cookieOptions,
    httpOnly: false
  });

  return session;
}

export async function getSessionByToken(rawToken: string | undefined) {
  if (!rawToken) return null;
  return prisma.session.findFirst({
    where: {
      tokenHash: digest(rawToken),
      revokedAt: null,
      expiresAt: { gt: new Date() },
      user: { status: "ACTIVE" }
    },
    include: {
      user: {
        include: {
          roles: { include: { role: true } }
        }
      }
    }
  });
}

export async function getCurrentSession() {
  const cookieStore = await cookies();
  return getSessionByToken(cookieStore.get(SESSION_COOKIE)?.value);
}

export async function revokeSession(sessionId: string): Promise<void> {
  await prisma.session.updateMany({
    where: { id: sessionId, revokedAt: null },
    data: { revokedAt: new Date() }
  });
}

export async function clearSessionCookies(): Promise<void> {
  const cookieStore = await cookies();
  cookieStore.delete(SESSION_COOKIE);
  cookieStore.delete(CSRF_COOKIE);
}

export async function requireCsrf(session: { csrfTokenHash: string }, token: string | undefined): Promise<void> {
  if (!token || csrfDigest(token) !== session.csrfTokenHash) {
    throw new AppError("FORBIDDEN", "Permintaan tidak memiliki CSRF token yang valid.", 403);
  }
}
