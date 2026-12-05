import { hub, padlock, plug, relay } from '@lucasmarkes/hairline';

/** A Hairline figure (MIT, @lucasmarkes/hairline): a line drawing that plays and answers the pointer. */
export type Figure = typeof relay;

export const statement =
	'Your stock-firmware satellite joins your OpenWrt router over Wi-Fi, takes your network names and passwords, and finds its own way back after a power cut.';

export const stories: { title: string; text: string; proof: string; figure: Figure }[] = [
	{
		title: 'No OpenWrt port needed',
		text: 'Many mesh satellites, like the TP-Link Archer AX12, will never run OpenWrt. They do speak EasyMesh. meshkeeper plays the controller they are looking for, so they join your OpenWrt router instead of a vendor one.',
		proof: 'Keep the cheap satellite. Keep OpenWrt on the router.',
		figure: relay
	},
	{
		title: 'Your Wi-Fi, copied for you',
		text: 'meshkeeper pushes your network names and passwords to the satellite, one set per radio. Change your normal Wi-Fi password and the satellite stays connected, because it joins over a separate hidden backhaul network.',
		proof: 'Your names and passwords are set in one place.',
		figure: padlock
	},
	{
		title: 'Back after a power cut',
		text: 'A satellite that lost power boots, searches, and never reconnects on its own. meshkeeper sees its probes, opens WPS on the router by itself, and you press WPS on the satellite once.',
		proof: 'One button press, no web page, no SSH.',
		figure: plug
	},
	{
		title: 'One small binary',
		text: 'A single static Zig binary run as a service under its own user, with no runtime dependencies beyond OpenWrt. Builds for MIPS, ARM, AArch64 and x86_64 routers.',
		proof: 'No runtime to install.',
		figure: hub
	}
];

export const install = `# take the apk for your CPU (apk --print-arch) from the latest release
apk add --allow-untrusted ./meshkeeper-<version>-<arch>.apk
logread -e meshkeeper`;
