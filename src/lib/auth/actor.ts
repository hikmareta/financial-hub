import { AppError } from "@/lib/errors/app-error";
import { getCurrentSession } from "@/lib/auth/session";
import { hasPermission } from "@/lib/auth/permissions";

export type ActorContext = {
  userId: string;
  username: string;
  roles: string[];
  sessionId: string;
};

export async function getActor(): Promise<ActorContext | null> {
  const session = await getCurrentSession();
  if (!session) return null;
  return {
    userId: session.user.id,
    username: session.user.username,
    roles: session.user.roles.map(({ role }) => role.code),
    sessionId: session.id
  };
}

export async function requireActor(): Promise<ActorContext> {
  const actor = await getActor();
  if (!actor) throw new AppError("AUTHENTICATION_REQUIRED", "Autentikasi diperlukan.", 401);
  return actor;
}

export async function requirePermission(permission: string): Promise<ActorContext> {
  const actor = await requireActor();
  if (!hasPermission(actor.roles, permission)) {
    throw new AppError("FORBIDDEN", "Akses tidak diizinkan.", 403);
  }
  return actor;
}
