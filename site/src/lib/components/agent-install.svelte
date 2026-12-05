<script lang="ts">
	import CheckIcon from '@lucide/svelte/icons/check';
	import CopyIcon from '@lucide/svelte/icons/copy';
	import { Button } from './ui/button';
	import * as Card from './ui/card';

	let { product, guide }: { product: string; guide: string } = $props();
	const prompt = $derived(
		`Install ${product} on my OpenWrt router. Follow the guide at ${guide}. Check my setup first, show me each command, and wait for my yes before anything changes.`
	);
	let copied = $state(false);
	async function copy() {
		await navigator.clipboard.writeText(prompt);
		copied = true;
		setTimeout(() => (copied = false), 2000);
	}
</script>

<Card.Root>
	<Card.Header>
		<Card.Title>Or let your AI assistant do it</Card.Title>
		<Card.Description>
			Paste this into Claude Code, Codex or Cursor. It looks at your router first and asks before every change.
		</Card.Description>
	</Card.Header>
	<Card.Content class="grid gap-3">
		<pre class="whitespace-pre-wrap font-mono text-sm leading-relaxed">{prompt}</pre>
		<div class="flex flex-wrap items-center gap-3">
			<Button size="sm" variant="outline" onclick={copy}>
				{#if copied}<CheckIcon />Copied{:else}<CopyIcon />Copy prompt{/if}
			</Button>
			<a class="text-sm underline underline-offset-4" href={guide}>Read the guide</a>
		</div>
	</Card.Content>
</Card.Root>
