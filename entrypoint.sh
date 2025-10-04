#!/usr/bin/env bash
set -euo pipefail

IMG="${AOSP_EXT_IMG:-/var/lib/aosp/aosp.img}"
MNT="${AOSP_MOUNT:-/aosp}"
SIZE="${AOSP_EXT_SIZE:-200G}"
U="${UID:-1000}"
G="${GID:-1000}"

mkdir -p "$(dirname "$IMG")" "$MNT"

if [ ! -f "$IMG" ]; then
  echo "Creating ext4 image ($SIZE) at $IMG ..."
  if command -v fallocate >/dev/null 2>&1; then
    fallocate -l "$SIZE" "$IMG"
  else
    # fallback if fallocate not available
    dd if=/dev/zero of="$IMG" bs=1M count=0 seek=$(( ${SIZE%G} * 1024 ))
  fi
  mkfs.ext4 -F "$IMG"
fi

# Set up loop device and mount
LOOPDEV="$(losetup -f --show "$IMG")"
trap 'umount -lf "$MNT" || true; losetup -d "$LOOPDEV" || true' EXIT

mount -t ext4 -o rw "$LOOPDEV" "$MNT"
chown -R "$U:$G" "$MNT" || true

echo "Mounted $IMG on $MNT (loop=$LOOPDEV)."
exec "$@"
