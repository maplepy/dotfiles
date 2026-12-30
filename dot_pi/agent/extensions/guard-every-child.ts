// Subagents run without the parent's extensions unless required here.
// From pi-subagents docs/agents.md, "Keep a guard in every child".
import { createRequire } from "node:module";
import { homedir } from "node:os";
import { join } from "node:path";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const agent = join(homedir(), ".pi/agent");
const modules = join(agent, "npm/node_modules");
const GUARDS = [
	{ id: "permissions", path: join(agent, "extensions/permissions.ts") },
	{ id: "redact", path: join(modules, "@spences10/pi-redact/dist/index.js") },
];

export default function (pi: ExtensionAPI) {
	let registration: { dispose(): void } | undefined;
	let failure: string | undefined;
	pi.on("session_start", async (_event, ctx) => {
		try {
			const api = createRequire(join(modules, "pi-subagents/package.json")).resolve("pi-subagents/required-child-extensions");
			const { registerRequiredChildExtensions } = await import(api);
			registration?.dispose();
			registration = registerRequiredChildExtensions({ sessionId: ctx.sessionManager.getSessionId(), extensions: GUARDS });
			failure = undefined;
		} catch (error) {
			failure = `Guard not registered for children: ${(error as Error).message}. Fix the path and restart Pi.`;
			throw error;
		}
	});
	const launches = new Set(["subagent", "subagent_workflow", "subagent_resume"]);
	pi.on("tool_call", (event) => (failure && launches.has(event.toolName) ? { block: true, reason: failure } : undefined));
	pi.on("session_shutdown", () => registration?.dispose());
}
