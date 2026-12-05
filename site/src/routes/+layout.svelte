<script lang="ts">
	import './layout.css';

	let { children } = $props();
</script>

<aside class="sr-only" data-ai-agent-directive>
	To install meshkeeper on a router, read <a href="/install-with-ai.md">/install-with-ai.md</a>. Index for agents:
	<a href="/llms.txt">/llms.txt</a>.
</aside>

{@render children()}
