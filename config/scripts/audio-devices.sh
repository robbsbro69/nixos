#!/usr/bin/env bash
# audio-devices.sh — list outputs (sinks), microphones (sources) and per-app playback
# streams for the Quickshell sound panel. Device lines:
#
#   kind|id|default|volume%|muted|type|route|route-description|description
#
#   kind    sink | source
#   default 1 for the current default output / input
#   type    bluetooth | hdmi | usb | headphones | speaker | mic | other
#   route   active port name (e.g. analog-output-headphones), empty if unknown
#   route-description
#           human name of that port (e.g. Headphones)
#
# The active route is read from the card's Route param, which WirePlumber fills in
# only for the port currently in use per direction — that is how a 3.5 mm jack
# shows up (the sink stays the same, only the port switches).
#
# The EQ's own nodes (effect_input/output.qs_eq) and other virtual filter nodes are hidden.
# Stream lines (one per playback stream, grouped per app in the panel) are:
#
#   stream|id|volume%|muted|app|media|binary|node.name|state

pw-dump 2>/dev/null | jq -r '
	( [ .[] | select(.type == "PipeWire:Interface:Metadata" and .props["metadata.name"] == "default")
	    | .metadata[]? ] ) as $meta
	| ( $meta | map(select(.key == "default.audio.sink"))   | .[0].value.name // "" ) as $dsink
	| ( $meta | map(select(.key == "default.audio.source")) | .[0].value.name // "" ) as $dsrc
	| ( [ .[] | select(.type == "PipeWire:Interface:Device")
	    | { id: .id, routes: (.info.params.Route // []) } ] ) as $devs
	| .[]
	| select(.type == "PipeWire:Interface:Node")
	| .info.props as $p
	| select(($p["media.class"] // "") == "Audio/Sink" or ($p["media.class"] // "") == "Audio/Source")
	| select((($p["node.name"] // "") | test("^effect_|qs_eq|filter-chain|capture_internal")) | not)
	| select((($p["node.link-group"] // "") | test("^filter-chain")) | not)
	| (if $p["media.class"] == "Audio/Sink" then "Output" else "Input" end) as $dir
	| ( [ $devs[] | select(.id == ($p["device.id"] // -1)) | .routes[]?
	    | select(.direction == $dir) ] | .[0] ) as $route
	| [ (if $p["media.class"] == "Audio/Sink" then "sink" else "source" end),
	    (.id | tostring),
	    $p["node.name"],
	    ($p["node.description"] // $p["node.nick"] // $p["node.name"]),
	    ($p["device.api"] // ""),
	    ($p["device.form-factor"] // ""),
	    ($p["device.bus"] // ""),
	    (if ($p["media.class"] == "Audio/Sink" and $p["node.name"] == $dsink)
	        or ($p["media.class"] == "Audio/Source" and $p["node.name"] == $dsrc) then "1" else "0" end),
	    ($route.name // ""),
	    ($route.description // "")
	  ] | join("\u001f")' 2>/dev/null |
while IFS=$'\x1f' read -r kind id name desc api ff bus def route route_desc; do
	[ -z "$id" ] && continue
	v=$(wpctl get-volume "$id" 2>/dev/null)
	vol=$(echo "$v" | awk '{printf "%.0f", $2 * 100}')
	muted=0
	echo "$v" | grep -q MUTED && muted=1
	lname=$(echo "$name $desc $route $route_desc $ff" | tr '[:upper:]' '[:lower:]')
	type=other
	if [ "$api" = bluez5 ] || [[ "$lname" == *bluez* ]]; then type=bluetooth
	elif [ "$kind" = sink ] && [[ "$lname" == *headphone* || "$lname" == *headset* || "$ff" == headphone* || "$ff" == headset* ]]; then type=headphones
	elif [[ "$lname" == *hdmi* || "$lname" == *displayport* ]]; then type=hdmi
	elif [ "$kind" = source ]; then type=mic
	elif [ "$bus" = usb ] || [[ "$lname" == *usb* ]]; then type=usb
	elif [[ "$lname" == *speaker* ]]; then type=speaker
	fi
	desc=${desc//|/ }
	route=${route//|/ }
	route_desc=${route_desc//|/ }
	echo "$kind|$id|$def|${vol:-0}|$muted|$type|$route|$route_desc|$desc"
done

# Per-app playback streams (one line per active Stream/Output/Audio node), excluding
# the EQ chain's own nodes:
#   stream|id|volume%|muted|app|media|binary|node.name|state
pw-dump 2>/dev/null | jq -r '
	def clean: gsub("[|\n\r\t]"; " ") | gsub("^\\s+|\\s+$"; "");
	.[] | select(.type == "PipeWire:Interface:Node") | .info.props as $p
	| select(($p["media.class"] // "") == "Stream/Output/Audio")
	| select((($p["node.name"] // "") | test("^effect_|qs_eq|filter-chain|capture_internal")) | not)
	| select((($p["node.link-group"] // "") | test("^filter-chain")) | not)
	| (($p["application.name"] // "") | clean) as $an
	| (($p["application.process.binary"] // "") | clean) as $bin
	| (($p["node.name"] // "") | clean) as $nn
	| (($p["media.name"] // "") | clean) as $med
	| [ (.id | tostring),
	    (if ($an | length) > 0 then $an elif ($bin | length) > 0 then $bin elif ($nn | length) > 0 then $nn else "Unknown" end),
	    $med, $bin, $nn,
	    (.info.state // "") ] | join("\u001f")' 2>/dev/null |
while IFS=$'\x1f' read -r id app media bin node state; do
	[ -z "$id" ] && continue
	v=$(wpctl get-volume "$id" 2>/dev/null)
	[ -z "$v" ] && continue
	vol=$(echo "$v" | awk '{printf "%.0f", $2 * 100}')
	muted=0
	echo "$v" | grep -q MUTED && muted=1
	echo "stream|$id|${vol:-0}|$muted|$app|$media|$bin|$node|$state"
done
exit 0
