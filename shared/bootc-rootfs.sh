#!/usr/bin/env bash

set -xeuo pipefail

rm -rf /boot /home /root /usr/local /srv /opt /mnt /var /usr/lib/sysimage/log /usr/lib/sysimage/cache/pacman/pkg

mkdir -p /sysroot /boot /usr/lib/ostree /var

ln -sT sysroot/ostree /ostree && ln -sT var/roothome /root && ln -sT var/srv /srv && ln -sT var/opt /opt && ln -sT var/mnt /mnt && ln -sT var/home /home && ln -sT ../var/usrlocal /usr/local

echo "$(for dir in opt home srv mnt usrlocal ; do echo "d /var/$dir 0755 root root -" ; done)" | tee -a "/usr/lib/tmpfiles.d/bootc-base-dirs.conf"

printf "d /var/roothome 0700 root root -\nd /run/media 0755 root root -" | tee -a "/usr/lib/tmpfiles.d/bootc-base-dirs.conf"

printf '[composefs]\nenabled = yes\n[sysroot]\nreadonly = true\n' | tee "/usr/lib/ostree/prepare-root.conf"

# /run and /tmp are tmpfs at runtime, so anything packages left there is dead
# weight. Skip whatever the container runtime mounted for this build step.
# mountpoint follows symlinks, so don't ask it about them (/run/shm -> /dev/shm).
find /run /tmp -mindepth 1 \( ! -type l -exec mountpoint -q {} \; \) -prune -o -print0 |
  sort -rz |
  while IFS= read -r -d '' path; do
    if [[ -d ${path} && ! -L ${path} ]]; then
      # Fails only for a directory that still holds a pruned mount point
      rmdir "${path}" 2>/dev/null || true
    else
      rm -f "${path}"
    fi
  done
