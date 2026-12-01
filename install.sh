#!/bin/bash
CONSOLE_IP="${1:-192.168.0.214}"
LANG_PACK="${2:-en}"

echo "Installing AlphaTheta XDJ-AZ UI + Pioneer Blue Waveform on PRIME 4 G2 ($CONSOLE_IP)..."
scp -r ./Skins/* root@"$CONSOLE_IP":/data/enginex/ui/packs/"$LANG_PACK"/Skins/ && \
ssh root@"$CONSOLE_IP" "printf '0\n' > /data/enginex/ui/boot-failures && rm -rf /data/enginex/ui/qml-cache/* /data/enginex/ui/.safe-mode* && systemctl restart engine.service"
echo "Done! UI restarted."
