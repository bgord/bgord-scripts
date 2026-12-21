import { Database } from "bun:sqlite";
import { drizzle } from "drizzle-orm/bun-sqlite";
import { migrate } from "drizzle-orm/bun-sqlite/migrator";

const sqlite = new Database(process.env["DATABASE_PATH"] ?? "sqlite.db");
sqlite.run("PRAGMA foreign_keys = ON");

migrate(drizzle(sqlite), { migrationsFolder: "infra/drizzle" });

sqlite.close();
