import { createHash, randomBytes } from "node:crypto";
import { createReadStream } from "node:fs";
import { mkdir, readFile, stat, writeFile } from "node:fs/promises";
import { resolve, sep } from "node:path";
import { Readable } from "node:stream";
import { getConfig } from "@/lib/config/env";

export type ScanStatus = "QUARANTINED" | "SCANNING" | "CLEAN" | "REJECTED" | "SCAN_ERROR";

export type StoredObject = {
  objectKey: string;
  checksumSha256: string;
  sizeBytes: number;
  mimeType: string;
  scanStatus: ScanStatus;
};

export type PrivateStorage = {
  put(input: {
    environment: string;
    documentId: string;
    versionId: string;
    content: Uint8Array;
    mimeType: string;
  }): Promise<StoredObject>;
  get(objectKey: string): Promise<Buffer>;
  getStream(objectKey: string): Readable;
  health(): Promise<boolean>;
  publicUrl(objectKey: string): never;
};

function safeSegment(value: string): string {
  return value.replace(/[^a-zA-Z0-9_-]/g, "_").slice(0, 120);
}

function ensurePrivatePath(root: string, objectKey: string): string {
  const absoluteRoot = resolve(root);
  const absolutePath = resolve(root, objectKey);
  if (absolutePath !== absoluteRoot && !absolutePath.startsWith(`${absoluteRoot}${sep}`)) {
    throw new Error("Invalid private storage object key.");
  }
  return absolutePath;
}

function assertUploadSize(sizeBytes: number): void {
  if (sizeBytes > getConfig().MAX_UPLOAD_BYTES) {
    throw new Error("Uploaded object exceeds the configured private storage limit.");
  }
}

class LocalPrivateStorage implements PrivateStorage {
  constructor(private readonly root: string) {}

  async put(input: Parameters<PrivateStorage["put"]>[0]): Promise<StoredObject> {
    assertUploadSize(input.content.byteLength);
    const checksumSha256 = createHash("sha256").update(input.content).digest("hex");
    const prefix = randomBytes(12).toString("hex");
    const objectKey = `${safeSegment(input.environment)}/${prefix}/${safeSegment(input.documentId)}/${safeSegment(input.versionId)}/payload`;
    const absolutePath = ensurePrivatePath(this.root, objectKey);
    await mkdir(resolve(absolutePath, ".."), { recursive: true });
    await writeFile(absolutePath, input.content, { flag: "wx", mode: 0o600 });
    return {
      objectKey,
      checksumSha256,
      sizeBytes: input.content.byteLength,
      mimeType: input.mimeType,
      scanStatus: "QUARANTINED"
    };
  }

  async get(objectKey: string): Promise<Buffer> {
    return readFile(ensurePrivatePath(this.root, objectKey));
  }

  getStream(objectKey: string) {
    return createReadStream(ensurePrivatePath(this.root, objectKey));
  }

  async health(): Promise<boolean> {
    try {
      await mkdir(this.root, { recursive: true });
      await stat(this.root);
      return true;
    } catch {
      return false;
    }
  }

  publicUrl(): never {
    throw new Error("Private storage does not expose public URLs.");
  }
}

class MemoryPrivateStorage implements PrivateStorage {
  private readonly objects = new Map<string, Buffer>();

  async put(input: Parameters<PrivateStorage["put"]>[0]): Promise<StoredObject> {
    assertUploadSize(input.content.byteLength);
    const checksumSha256 = createHash("sha256").update(input.content).digest("hex");
    const objectKey = `memory/${randomBytes(24).toString("hex")}/payload`;
    this.objects.set(objectKey, Buffer.from(input.content));
    return {
      objectKey,
      checksumSha256,
      sizeBytes: input.content.byteLength,
      mimeType: input.mimeType,
      scanStatus: "QUARANTINED"
    };
  }

  async get(objectKey: string): Promise<Buffer> {
    const content = this.objects.get(objectKey);
    if (!content) throw new Error("Private object not found.");
    return content;
  }

  getStream(objectKey: string) {
    return Readable.from(this.objects.get(objectKey) ?? []);
  }

  async health(): Promise<boolean> {
    return true;
  }

  publicUrl(): never {
    throw new Error("Private storage does not expose public URLs.");
  }
}

export function createPrivateStorage(): PrivateStorage {
  const config = getConfig();
  return config.STORAGE_DRIVER === "memory"
    ? new MemoryPrivateStorage()
    : new LocalPrivateStorage(config.STORAGE_ROOT);
}

export function assertCleanScan(scanStatus: ScanStatus): void {
  if (scanStatus !== "CLEAN") {
    throw new Error("Document is not available until the security scan is CLEAN.");
  }
}
