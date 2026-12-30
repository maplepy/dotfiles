// Port of the permission rules in ~/.config/opencode/opencode.jsonc.
// shortcut: matches command text, so `bash -c "..."` slips through; sandbox Pi if that matters.
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const start = String.raw`(?:^|[;&|\n(\x60])\s*(?:\w+=\S+\s+)*`;
const rule = (body: string) => new RegExp(start + body);
const deny = rule(String.raw`(?:sudo|su)(?=\s|$)`);
const ask = [
	String.raw`(?:rm|curl|wget)\s`,
	String.raw`git\s+(?:push|clean|reset\s+--hard)\b`,
	String.raw`(?:npm|cargo)\s+publish\b`,
	String.raw`gh\s[^;&|\n]*\s(?:delete|merge)`,
	String.raw`gh\s+api\s+(?:-X\s+|--method[\s=])DELETE\b`,
].map(rule);

export const check = (tool: string, command = ""): "deny" | "ask" | undefined => {
	if (tool !== "bash") return;
	if (deny.test(command)) return "deny";
	if (ask.some((r) => r.test(command))) return "ask";
};

export default function (pi: ExtensionAPI) {
	pi.on("tool_call", async (event, ctx) => {
		const command = (event.input as { command?: string }).command;
		const effect = check(event.toolName, command);
		if (!effect) return;
		if (effect === "deny") return { block: true, reason: "Denied by permission rules" };
		if (!ctx.hasUI) return { block: true, reason: "Needs confirmation, but there is no UI" };
		const choice = await ctx.ui.select(`Allow?\n\n  ${command ?? event.toolName}`, ["Yes", "No"]);
		if (choice !== "Yes") return { block: true, reason: "Blocked by user" };
	});
}
