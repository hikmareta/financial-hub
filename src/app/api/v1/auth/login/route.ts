import { z } from "zod";
import { verifyPassword } from "@/lib/auth/password";
import { createSession } from "@/lib/auth/session";
import { prisma } from "@/lib/db/prisma";
import { AppError } from "@/lib/errors/app-error";
import { noStore, success } from "@/lib/http/envelope";
import { routeError } from "@/lib/http/route-error";
import { requestIdFromHeaders } from "@/lib/http/request-context";

const loginSchema = z.object({
  username: z.string().trim().min(1).max(120),
  password: z.string().min(1).max(1024)
});

export const dynamic = "force-dynamic";

export async function POST(request: Request) {
  const requestId = requestIdFromHeaders(request.headers);
  try {
    const input = loginSchema.parse(await request.json());
    const user = await prisma.user.findFirst({
      where: { username: input.username, status: "ACTIVE" },
      select: { id: true, passwordHash: true }
    });
    const valid = user ? await verifyPassword(input.password, user.passwordHash) : false;
    if (!valid || !user) {
      throw new AppError("AUTHENTICATION_REQUIRED", "Username atau password tidak valid.", 401);
    }
    const session = await createSession(user.id);
    return noStore(success({ session_expires_at: session.expiresAt.toISOString() }, requestId));
  } catch (error) {
    return noStore(routeError(error, requestId, "/api/v1/auth/login"));
  }
}
