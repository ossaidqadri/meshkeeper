# meshkeeper

A tiny EasyMesh (Multi-AP) controller for OpenWrt. It lets a stock-firmware satellite like the TP-Link Archer AX12 join an OpenWrt main router over Wi-Fi, take the router's network names and passwords, and rejoin by itself after a power cut with one WPS press on the satellite.

One static Zig binary, no runtime dependencies beyond OpenWrt. Project page: https://meshkeeper.ossaid.workers.dev

> **Pairs with [Nyx](https://github.com/ossaidqadri/nyx-openwrt)**, a plain-language admin UI for the same router. meshkeeper keeps the satellite in the mesh; Nyx is where you manage the router around it ([live demo](https://nyx-openwrt.ossaid.workers.dev/nyx/)). Built and run together on one Archer C6.

<p align="center">
  <img src="docs/images/topology.svg" alt="meshkeeper on an OpenWrt router pushes Wi-Fi names and passwords to a stock-firmware satellite over a hidden 5 GHz backhaul" width="860">
</p>

More: [how it works](docs/design.md), [what we ran into](docs/field-notes.md), [building](docs/building.md).

Prefer an assistant to do the install? Point Claude Code, Codex or Cursor at [docs/install-with-ai.md](docs/install-with-ai.md); it checks first and asks before each change.

## Tested on, and limits

TP-Link Archer C6 v2 (US) on OpenWrt 25.12.6 as the main router, Archer AX12 (US) v1 on stock firmware 1.5.1 as the satellite, 5 GHz backhaul. Other EasyMesh satellites might work but haven't been tried; reports welcome.

Limits: one satellite tested (the table holds 4), 5 GHz backhaul only, Multi-AP profile 1, WPA2 on the satellite's networks, no message fragmenting (the AX12 never needs it).

## Setup

### 1. Router Wi-Fi

WPS needs a full wpad, not `wpad-basic`: `apk del wpad-basic-mbedtls && apk add wpad-mbedtls && /etc/init.d/wpad restart`. Add a hidden backhaul network on the radio the satellite will use, and point your 5 GHz network's WPS at it:

```
config wifi-iface 'meshbh'
	option device 'radio0'
	option mode 'ap'
	option network 'lan'
	option ssid 'bh-<8 random characters>'
	option hidden '1'
	option encryption 'psk2'
	option key '<32 random characters>'
	option multi_ap '1'
	option wds '1'

config wifi-iface 'wifinet1'
	# your normal 5 GHz network
	option multi_ap '2'
	option wps_pushbutton '1'
	option multi_ap_backhaul_ssid 'bh-<same as above>'
	option multi_ap_backhaul_key '<same as above>'
```

Generate the SSID and key on the router, e.g. `tr -dc 'A-Za-z0-9' </dev/urandom | head -c 32`, check they're not empty, then `wifi reload`.

Keep `wds '1'`: without it the satellite joins as a plain client and its traffic is dropped. Keep the key long: OpenWrt 25.12 won't hand out an 8-character backhaul password over WPS. A separate backhaul network also means changing your normal Wi-Fi password doesn't kick the satellite off.

### 2. Install

Add the signed feed for your router's CPU and install:

```
arch=$(apk --print-arch)
wget -O /etc/apk/keys/meshkeeper.rsa.pub https://ossaidqadri.github.io/meshkeeper/$arch/meshkeeper.rsa.pub
echo https://ossaidqadri.github.io/meshkeeper/$arch/packages.adb >> /etc/apk/repositories.d/customfeeds.list
apk update && apk add meshkeeper
```

`apk upgrade` then picks up new releases. Without the feed, take the apk for your CPU from the release page and `apk add --allow-untrusted ./meshkeeper-<version>-<arch>.apk`.

It creates the `meshkeeper` user, installs the service and starts it. `logread -e meshkeeper` shows what it's doing.

Optional: `apk add luci-app-meshkeeper` adds a Status, Mesh page in LuCI showing every wireless device, which router it's on and how well that router hears it. Log out of LuCI and back in after.

### 3. Pair the satellite once

Put the satellite in EasyMesh satellite mode from its own web page (AX12: Advanced, EasyMesh, Change Mode, Satellite Router). After it reboots, open WPS on the router's 5 GHz network (`ubus call hostapd.phy0-ap0 wps_start`, your interface name may differ) and short press WPS on the satellite. Within a minute or two meshkeeper pushes your network names plus the suffix you configured. Each radio's first push restarts the satellite's Wi-Fi, so expect up to two more WPS presses during first setup.

Don't log into the satellite's own web page afterwards: on the AX12 that flips it back to router mode and drops the link.

## Configuration

`/etc/config/meshkeeper`:

```
config controller 'main'
	# Bridge the satellite's 1905 frames arrive on.
	option interface 'br-lan'
	# Wireless sections whose SSID and key the satellite's 2.4 and 5 GHz radios copy.
	option fronthaul_2g 'wifinet0'
	option fronthaul_5g 'wifinet1'
	# Appended to the copied SSIDs, e.g. ' Ext'; empty for one shared name.
	option ssid_suffix ' Ext'
	# Open the router's WPS window by itself when a known satellite is searching.
	option auto_wps '1'
	# Suggest a better router to clients (802.11v): '1' on, 'log' to only log.
	option steering '0'
```

Set `fronthaul_2g` and `fronthaul_5g` to your own wireless section names (`uci show wireless | grep =wifi-iface`). A wrong name logs "wireless section not found" and pushes nothing; anonymous sections can't be picked. What `auto_wps` risks: [docs/design.md](docs/design.md#security). How steering decides: [docs/design.md](docs/design.md#steering).

`meshkeeper --observe` watches the traffic without sending anything, opening WPS or writing to flash.

## Contributing

Reports from other routers and satellites are the most useful thing: open an issue with your board, OpenWrt version, satellite model and `logread -e meshkeeper`. Code changes: see [building](docs/building.md). For the router's own admin page, see [Nyx](https://github.com/ossaidqadri/nyx-openwrt).

## License

MIT, see [LICENSE](LICENSE).

Wi-Fi EasyMesh is a trademark of Wi-Fi Alliance. meshkeeper isn't certified or affiliated with them, or with TP-Link.
