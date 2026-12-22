// Runs before `bun install`, so it can't import any packages, @bgord/bun included

type LockfileEntry = { key: string; tuple: unknown[] };

interface LockfileReaderPort {
  read(): Promise<LockfileEntry[]>;
}

class LockfileReaderBunAdapter implements LockfileReaderPort {
  private static readonly SUPPORTED_VERSION = 2;

  constructor(private readonly path: string) {}

  async read(): Promise<LockfileEntry[]> {
    const lockfile = Bun.JSONC.parse(await Bun.file(this.path).text()) as {
      lockfileVersion: number;
      packages: Record<string, unknown[]>;
    };

    if (lockfile.lockfileVersion !== LockfileReaderBunAdapter.SUPPORTED_VERSION) {
      throw new Error(`Unsupported lockfileVersion: ${lockfile.lockfileVersion}`);
    }

    return Object.entries(lockfile.packages).map(([key, tuple]) => ({ key, tuple }));
  }
}

interface LockfileRule {
  readonly message: string;
  passes(entry: LockfileEntry, keys: ReadonlySet<string>): boolean;
}

class PackageComesFromRegistry implements LockfileRule {
  readonly message = "not a registry package";

  // Git, tarball, and file sources have a different tuple shape
  passes({ tuple }: LockfileEntry): boolean {
    return tuple.length === 4 && typeof tuple[1] === "string";
  }
}

class RegistryIsDefault implements LockfileRule {
  readonly message = "custom registry";

  // Bun stores the default registry as an empty string
  passes({ tuple }: LockfileEntry): boolean {
    return tuple[1] === "";
  }
}

class IntegrityIsSha512 implements LockfileRule {
  readonly message = "missing sha512 integrity";

  passes({ tuple }: LockfileEntry): boolean {
    return String(tuple[3]).startsWith("sha512-");
  }
}

class NameMatchesResolution implements LockfileRule {
  readonly message = "resolves to a different package";

  // Nested packages are keyed as <parent>/<name>
  passes({ key, tuple }: LockfileEntry, keys: ReadonlySet<string>): boolean {
    const resolution = String(tuple[0]);
    const name = resolution.slice(0, resolution.lastIndexOf("@"));

    return key === name || (key.endsWith(`/${name}`) && keys.has(key.slice(0, -name.length - 1)));
  }
}

type Dependencies = { LockfileReader: LockfileReaderPort; rules: LockfileRule[] };

class LockfileInspector {
  constructor(private readonly deps: Dependencies) {}

  async inspect(): Promise<string[]> {
    const entries = await this.deps.LockfileReader.read();
    const keys = new Set(entries.map((entry) => entry.key));

    return entries.flatMap((entry) => {
      const broken = this.deps.rules.find((rule) => !rule.passes(entry, keys));

      if (!broken) return [];

      const source = entry.tuple.slice(0, 2).filter((part) => typeof part === "string" && part !== "");

      return [`${entry.key}: ${broken.message} (${source.join(" from ")})`];
    });
  }
}

(async function main() {
  const LockfileReader = new LockfileReaderBunAdapter("bun.lock");

  const inspector = new LockfileInspector({
    LockfileReader,
    rules: [
      new PackageComesFromRegistry(),
      new RegistryIsDefault(),
      new IntegrityIsSha512(),
      new NameMatchesResolution(),
    ],
  });

  const violations = await inspector.inspect();

  if (violations.length > 0) {
    console.log(violations.join("\n"));
    console.log(`Found ${violations.length} lockfile violation(s)`);
    process.exit(1);
  }
})();
