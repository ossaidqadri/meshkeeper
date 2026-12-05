<script lang="ts">
	import { relay } from '@lucasmarkes/hairline';
	import { fade } from 'svelte/transition';
	import { Badge } from '#lib/components/ui/badge/index.js';
	import { Button } from '#lib/components/ui/button/index.js';
	import * as Card from '#lib/components/ui/card/index.js';
	import { Separator } from '#lib/components/ui/separator/index.js';
	import AgentInstall from '#lib/components/agent-install.svelte';
	import { type Figure, install, statement, stories } from '#lib/content.js';

	const GITHUB = 'https://github.com/ossaidqadri/meshkeeper';
	const NYX = 'https://github.com/ossaidqadri/nyx-openwrt';
	const NYX_SITE = 'https://nyx-openwrt.ossaid.workers.dev';
	const words = statement.split(' ');

	// The story crossing the middle of the screen picks the figure.
	let active = $state(0);
	const watch = (i: number) => (el: HTMLElement) => {
		const io = new IntersectionObserver(
			([e]) => {
				if (e?.isIntersecting) active = i;
			},
			{ rootMargin: '-45% 0px -45% 0px' }
		);
		io.observe(el);
		return () => io.disconnect();
	};

	/** Mounts a Hairline figure that plays on its own until the pointer takes over. */
	const figureOf = (figure: Figure) => (el: HTMLElement) => {
		const fig = figure(el, { play: true, intensity: 0.6 });
		return () => fig.destroy();
	};

	// A fixed pseudo-random sky: the page is prerendered, so it must not change between builds.
	let seed = 11;
	const rnd = () => {
		seed = (seed * 16807) % 2147483647;
		return seed / 2147483647;
	};
	const stars = Array.from({ length: 80 }, () => ({
		x: rnd() * 100,
		y: rnd() * 100,
		s: rnd() < 0.85 ? 1 : 2,
		o: 0.3 + rnd() * 0.6
	}));
</script>

<style>
	.sky {
		background: linear-gradient(
			to bottom,
			rgb(40 14 1) 0rem,
			rgb(24 38 68) 12rem,
			rgb(24 38 68) 40%,
			rgb(90 118 159) 100%
		);
	}
	/* Scroll scene, CSS only: the hero stays pinned, the headline gives way to the statement and its
	   words light up in turn. Browsers without scroll timelines, and reduced motion, get the stacked page. */
	.layer {
		grid-area: 1 / 1;
	}
	.statement {
		margin-top: 18rem;
	}
	@supports (animation-timeline: view()) {
		@media (prefers-reduced-motion: no-preference) {
			.hero {
				height: 240vh;
				view-timeline-name: --hero;
			}
			.stage {
				position: sticky;
				top: 0;
				min-height: 100svh;
				align-content: center;
			}
			.statement {
				margin-top: 0;
				animation: show linear both;
				animation-timeline: --hero;
				animation-range: contain 12% contain 18%;
			}
			.headline {
				animation: hide linear both;
				animation-timeline: --hero;
				animation-range: contain 4% contain 14%;
			}
			.word {
				opacity: 0.25;
				animation: lit linear both;
				animation-timeline: --hero;
				animation-range: contain calc(20% + var(--i) * var(--step)) contain
					calc(23% + var(--i) * var(--step));
			}
			.rise {
				animation: rise linear both;
				animation-timeline: view();
				animation-range: entry 0% entry 80%;
			}
		}
	}
	@keyframes hide {
		to {
			opacity: 0;
			translate: 0 -3rem;
			pointer-events: none;
		}
	}
	@keyframes show {
		from {
			opacity: 0;
			translate: 0 3rem;
		}
	}
	@keyframes lit {
		to {
			opacity: 1;
		}
	}
	@keyframes rise {
		from {
			opacity: 0;
			translate: 0 4rem;
		}
	}
	.figure {
		--hairline-plate: var(--card);
		--hairline-hi: var(--foreground);
		--hairline-edge: oklch(0.72 0 0);
		--hairline-mid: oklch(0.48 0 0);
		--hairline-lo: oklch(0.32 0 0);
	}
	.figure.on-sky {
		--hairline-plate: rgb(24 38 68);
		--hairline-edge: rgb(214 224 240);
		--hairline-mid: rgb(150 168 198);
		--hairline-lo: rgb(104 124 160);
		filter: drop-shadow(0 0 12px rgb(150 180 230 / 0.25));
	}
	.stars {
		mask-image: linear-gradient(to bottom, #000 40%, transparent);
	}
	/* The topology, drawn once: router, hidden backhaul, satellite. */
	.dash {
		stroke-dasharray: 6 6;
		animation: flow 1.2s linear infinite;
	}
	@keyframes flow {
		to {
			stroke-dashoffset: -12;
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.dash {
			animation: none;
		}
	}
</style>

<svelte:head>
	<title>meshkeeper: use a stock-firmware EasyMesh satellite with OpenWrt</title>
	<meta
		name="description"
		content="meshkeeper is a tiny EasyMesh controller for OpenWrt. A stock-firmware satellite like the TP-Link Archer AX12 joins your router over Wi-Fi, copies your Wi-Fi names and passwords, and rejoins after a power cut."
	/>
</svelte:head>

<div class="sky relative isolate overflow-x-clip text-foreground">
	<div aria-hidden="true" class="stars pointer-events-none absolute inset-x-0 top-0 -z-10 h-[50rem]">
		{#each stars as s, i (i)}
			<span
				class="absolute rounded-full bg-white"
				style="left:{s.x}%;top:{s.y}%;width:{s.s}px;height:{s.s}px;opacity:{s.o}"
			></span>
		{/each}
	</div>

	<header class="mx-auto flex max-w-5xl items-center justify-between px-6 py-5">
		<a href="/" class="flex items-center gap-2 font-semibold">
			<img src="/favicon.svg" alt="" class="size-8" />meshkeeper
		</a>
		<nav class="flex gap-1">
			<Button variant="ghost" size="sm" href={NYX_SITE}>Nyx</Button>
			<Button variant="ghost" size="sm" href={GITHUB}>GitHub</Button>
		</nav>
	</header>

	<main class="mx-auto max-w-5xl px-6 pb-24">
		<section class="hero">
			<div class="stage grid items-center gap-10 pt-12 pb-16 md:grid-cols-[1fr_1.15fr]">
				<div class="grid justify-items-start gap-6">
					<div class="grid">
						<div class="layer headline grid gap-6">
							<h1 class="text-4xl font-semibold tracking-tight sm:text-5xl">
								Use a stock mesh satellite with OpenWrt
							</h1>
							<p class="text-lg text-white/80">
								meshkeeper is a tiny EasyMesh controller. A stock-firmware satellite joins your
								router over Wi-Fi, copies your network names and passwords, and rejoins after a
								power cut with one button press.
							</p>
						</div>
						<p
							class="layer statement text-3xl font-semibold tracking-tight sm:text-4xl"
							style="--step: calc(60% / {words.length})"
						>
							{#each words as w, i (i)}<span class="word" style="--i: {i}">{w}</span>{' '}{/each}
						</p>
					</div>
					<div class="flex flex-wrap gap-3">
						<Button size="lg" href={GITHUB}>Get it on GitHub</Button>
						<Button size="lg" variant="outline" href="#install">Install on a router</Button>
					</div>
					<p class="text-sm text-white/80">
						Tested with an Archer AX12 satellite and an Archer C6 running OpenWrt 25.12.
					</p>
				</div>
				<div
					aria-hidden="true"
					class="figure on-sky aspect-[5/4] w-full max-md:order-first max-md:mx-auto max-md:max-w-md md:scale-110"
					{@attach figureOf(relay)}
				></div>
			</div>
		</section>

		<!-- One figure panel stays put while the stories scroll past; it changes to the story in view. -->
		<section class="grid gap-10 py-16 md:grid-cols-2">
			<div aria-hidden="true" class="hidden md:block">
				<div class="figure sticky top-[15svh] grid aspect-[5/4] w-full overflow-hidden rounded-3xl border bg-card">
					{#each stories.filter((_, i) => i === active) as st (st.title)}
						<div
							class="[grid-area:1/1]"
							in:fade={{ duration: 400, delay: 150 }}
							out:fade={{ duration: 200 }}
							{@attach figureOf(st.figure)}
						></div>
					{/each}
					<div class="absolute inset-x-0 bottom-4 flex justify-center gap-1.5">
						{#each stories as st, i (st.title)}
							<span class="h-1 rounded-full bg-white transition-all duration-500 {i === active ? 'w-6 opacity-90' : 'w-1.5 opacity-30'}"></span>
						{/each}
					</div>
				</div>
			</div>
			<div>
				{#each stories as st, i (st.title)}
					<article
						class="grid min-h-[70svh] content-center gap-4 transition-opacity duration-500 md:opacity-35 {i === active ? 'md:opacity-100' : ''}"
						{@attach watch(i)}
					>
						<span class="font-mono text-sm text-white/60">0{i + 1}</span>
						<h2 class="text-3xl font-semibold tracking-tight sm:text-4xl">{st.title}</h2>
						<p class="text-lg text-white/80">{st.text}</p>
						<p class="font-medium">{st.proof}</p>
					</article>
				{/each}
			</div>
		</section>

		<section class="rise mx-auto grid max-w-3xl gap-6 py-16">
			<h2 class="text-3xl font-semibold tracking-tight sm:text-4xl">What it does between the two</h2>
			<Card.Root>
				<Card.Content>
					<svg viewBox="0 0 640 170" role="img" aria-label="An OpenWrt router running meshkeeper sends Wi-Fi names and passwords to a satellite over a hidden 5 GHz backhaul" class="w-full">
						<g fill="none" stroke="rgb(214 224 240)" stroke-width="1.5">
							<rect x="10" y="30" width="230" height="110" rx="14" />
							<rect x="400" y="30" width="230" height="110" rx="14" />
							<rect x="28" y="84" width="194" height="40" rx="8" stroke="rgb(158 186 255)" stroke-width="2" />
						</g>
						<path class="dash" d="M240 62 H400" fill="none" stroke="rgb(150 168 198)" stroke-width="2" />
						<path d="M240 104 H394" fill="none" stroke="rgb(158 186 255)" stroke-width="2.2" />
						<path d="M394 98 400 104 394 110z" fill="rgb(158 186 255)" />
						<g fill="white" font-family="ui-sans-serif, system-ui, sans-serif" text-anchor="middle">
							<text x="125" y="56" font-size="15" font-weight="600">Main router</text>
							<text x="125" y="73" font-size="11" fill-opacity="0.65">OpenWrt, any board</text>
							<text x="125" y="108" font-size="14" font-weight="600">meshkeeper</text>
							<text x="515" y="56" font-size="15" font-weight="600">Satellite</text>
							<text x="515" y="73" font-size="11" fill-opacity="0.65">stock firmware, e.g. Archer AX12</text>
							<text x="515" y="108" font-size="13">2.4 + 5 GHz, your names</text>
							<text x="320" y="52" font-size="11" fill-opacity="0.75">hidden 5 GHz backhaul</text>
							<text x="320" y="124" font-size="11" fill="rgb(158 186 255)">IEEE 1905: names + keys</text>
						</g>
					</svg>
				</Card.Content>
			</Card.Root>
		</section>

		<section id="install" class="mx-auto max-w-2xl py-16">
			<div class="rise grid gap-5">
				<h2 class="text-3xl font-semibold tracking-tight sm:text-4xl">Put it on your router</h2>
				<p class="text-lg text-white/80">
					Add a hidden backhaul network and a full <code>wpad</code> first (the
					<a class="underline underline-offset-4" href="{GITHUB}#setup">README</a> has the config), then:
				</p>
				<Card.Root>
					<Card.Content>
						<pre class="overflow-x-auto font-mono text-sm leading-relaxed">{install}</pre>
					</Card.Content>
				</Card.Root>
				<p class="text-white/75">
					Pair the satellite once over WPS and it is done. Prefer an assistant to do it?
					<a class="underline underline-offset-4" href="{GITHUB}/blob/main/docs/install-with-ai.md">Point Claude Code, Codex or Cursor at the install guide</a>.
				</p>
				<AgentInstall product="meshkeeper" guide="https://meshkeeper.ossaid.workers.dev/install-with-ai.md" />
				<Separator class="my-2" />
				<h3 class="text-xl font-semibold">Honest limits</h3>
				<div class="flex flex-wrap gap-2">
					<Badge variant="outline">one satellite tested</Badge>
					<Badge variant="outline">5 GHz backhaul only</Badge>
					<Badge variant="outline">WPA2 on the satellite</Badge>
					<Badge variant="outline">Multi-AP profile 1</Badge>
				</div>
				<p class="text-white/75">
					Other satellites might work. If you try one, an issue with the model and
					<code>logread -e meshkeeper</code> helps everyone.
				</p>
			</div>
		</section>

		<section class="rise mx-auto grid max-w-2xl gap-4 py-16 text-center">
			<h2 class="text-2xl font-semibold tracking-tight">Want an admin page for the router too?</h2>
			<p class="text-white/75">
				<a class="underline underline-offset-4" href={NYX_SITE}>Nyx</a> is a plain-language admin UI for
				OpenWrt: staged changes that roll back if they cut you off, a live network map, and about 2 MB on
				flash. Same author, built to run together with meshkeeper.
			</p>
			<div class="flex flex-wrap justify-center gap-3">
				<Button variant="outline" href={NYX_SITE}>See Nyx and its live demo</Button>
				<Button variant="ghost" href={NYX}>Nyx on GitHub</Button>
			</div>
		</section>
	</main>

	<footer class="border-t py-8 text-center text-sm text-white/75">
		MIT licence ·
		<a class="underline underline-offset-4" href={GITHUB}>github.com/ossaidqadri/meshkeeper</a>
		<p class="mx-auto mt-2 max-w-xl px-6 text-xs text-white/55">
			Wi-Fi EasyMesh is a trademark of Wi-Fi Alliance. meshkeeper isn't certified or affiliated with them,
			or with TP-Link.
		</p>
	</footer>
</div>
