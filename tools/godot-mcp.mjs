import { existsSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

const server = new URL("../.devtools/godot-mcp/build/index.js", import.meta.url);
if (!existsSync(fileURLToPath(server))) {
  console.error("Instale o servidor seguindo docs/desenvolvimento.md (Godot MCP).");
  process.exit(1);
}

if (!process.env.GODOT_PATH && process.platform === "darwin") {
  const locations = ["/Applications", join(homedir(), "Applications"), join(homedir(), "Downloads")];
  const engine = locations.map(dir => join(dir, "Godot.app/Contents/MacOS/Godot")).find(existsSync);
  if (engine) process.env.GODOT_PATH = engine;
}
await import(server.href);
