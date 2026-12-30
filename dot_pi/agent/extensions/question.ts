// Uses select/input, which work in the terminal and in Orca Chat (unlike Pi's custom-UI example).
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Type } from "typebox";

const OTHER = "Type your own answer";

export default function (pi: ExtensionAPI) {
	pi.registerTool({
		name: "question",
		label: "Question",
		description: "Ask the user a question with choices. Use when you need their decision to proceed.",
		parameters: Type.Object({
			question: Type.String(),
			options: Type.Array(Type.String(), { minItems: 1 }),
		}),
		executionMode: "sequential",
		async execute(_id, { question, options }, signal, _onUpdate, ctx) {
			const reply = (text: string) => ({ content: [{ type: "text" as const, text }], details: {} });
			if (!ctx.hasUI) return reply("No UI available; ask in plain text instead.");
			let answer = await ctx.ui.select(question, [...options, OTHER], { signal });
			if (answer === OTHER) answer = await ctx.ui.input(question, undefined, { signal });
			return reply(answer ? `User answered: ${answer}` : "User cancelled the question");
		},
	});
}
