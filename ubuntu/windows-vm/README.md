# Windows 11 on gianrtx

QEMU runs Windows under KVM while Ubuntu keeps T3 Code online. The VM uses
20 GiB of RAM and 12 threads pinned in pairs across the six shared Ryzen cores.

## Start and stop

Run these commands as `gianpaj` on Ubuntu. Run `windows-gpu` before the first GPU launch after boot or after using the RTX on Ubuntu.

```sh
windows-gpu
windows-test --gpu
```

After Windows shuts down and QEMU exits, run `ubuntu-gpu` to return the RTX
and HDMI audio to Ubuntu. It runs `nvidia-smi` to verify the card. The patched
kernel needs matching signed `nvidia` and `nvidia_uvm` modules for CUDA.
Ubuntu uses the integrated GPU for its desktop. Close GPU jobs before running
`windows-gpu` again.

Use the RTX 4060 Ti monitor, Apple keyboard and Bolt mouse. GPU mode disables
VNC. The Hyper-V reference clock and synthetic timers reduce audio dropouts.
The launcher hides AMD virtualization in this mode, so WSL2 and Memory
Integrity are unavailable. Switch to `windows-test --no-gpu` only after a full
Windows shutdown. Running `windows-test` alone selects VNC if VFIO isn't ready.

- `ssh windows-vm` opens PowerShell in a running guest.
- `windows-pause` freezes the VM in RAM. `windows-resume` continues it.
  The VM keeps the GPU and RAM. A power loss destroys the paused session.
- Before suspending or rebooting Ubuntu, resume Windows, save your work
  and run `ssh windows-vm 'shutdown /s /t 0'`. Wait for QEMU to exit.
  The launchers check for a live VM before clearing a stale PID file.

## Disks and recovery

**C:** Windows writes to `~/.local/state/win-kvm/preserve/session.qcow2`.
Keep its backing file at `/mnt/wd-check/win-kvm/base.qcow2` intact.
The native Windows installation has its own independent C: drive.

**D:** `windows-games-map` presents the physical Games partition as NVMe
with a temporary partition table. Native Windows sees the same game files.
Never mount Games on Ubuntu or boot native Windows while the VM is running,
paused or hibernated. Prefer a full shutdown. If Windows is already hibernated,
resume with the same CPU settings and devices.

If either NTFS check fails, the launcher starts without D:. Stop the VM
before investigating. Check the partition IDs against `lsblk -f -o +PARTUUID`
and check for mounts or a hibernated Windows session. Never force a writable mount.

For an unclean Games journal after a crash, back up the partition first.
The recovery used on this PC exposed only Games through a read-only mapping
with a writable qcow2 overlay. In Windows, verify the Games label and
`WinVMGames` disk serial before running `chkdsk D: /scan`. Shut down cleanly.
Only apply changes after verifying the scan and backing up the affected blocks.
Keep the temporary partition table off the physical SSD. Verify that
`ntfs-3g.probe --readwrite` succeeds on the unmounted partition before restarting.

## Restore the helpers

Run `./install.sh --links-only` to link the user commands and VM guard to
this checkout. `windows-resume` links to `windows-pause`. Edits and pulls
take effect on the next invocation. Rerun the command if you move the checkout.

For a full install, check the device IDs, partition UUIDs and username,
then run `./install.sh`. It also copies the disk helper and USB rules as
root-owned files. Reconnect the keyboard and receiver to apply the rules. Put
`~/.local/bin` on PATH. The scripts use Bash, Python 3, util-linux, psmisc,
dmsetup, ntfs-3g and the local QEMU 10.2.1 tree at `~/.local/opt/win-kvm/usr`.

Restore the VM files separately, including both qcow2 files, `preserve/vars.fd`,
the `sockets/` directory and private `vnc-password` under the VM state directory.
Keep disk images, passwords and keys out of Git. Add [the SSH alias](windows-vm.ssh)
to `~/.ssh/config`, restore the matching private key and verify the guest host
key before trusting it in `known_hosts`. QEMU forwards localhost port 2222 to
Windows OpenSSH. Run `windows-test --check` with the VM stopped to check the disk chain.

## Kernel and GRUB

The [AMD IVMD patch](kernel/amd-ivmd.patch) keeps pure firmware exclusions
reserved. The stock kernel marks them as direct mappings and blocks RTX
passthrough. Keep the signed packages, public MOK certificate and checksums
from `~/.local/share/win-kvm/kernels/7.0.14-48-ivmd/` in a separate backup.

To rebuild, start in a clean Linux 7.0.14 source tree. Set `vm` to the absolute
path of this directory. Copy Ubuntu's `canonical-certs.pem` and
`canonical-revoked-certs.pem` from the matching Ubuntu kernel source into
`certs/`. Use the Ubuntu 26.04 kernel build dependencies and GCC 15.

```sh
patch -p1 < "$vm/kernel/amd-ivmd.patch"
cp /boot/config-7.0.0-48-generic .config
patch .config < "$vm/kernel/config.patch"
make olddefconfig
make -s kernelrelease
make -j"$(nproc)" bindeb-pkg KDEB_PKGVERSION=7.0.14-48.48+ivmd1
```

Check for release `7.0.14-48-ivmd`. Compare the config hashes with
[kernel/config.sha256](kernel/config.sha256). Secure Boot requires signing
the kernel with an enrolled key. Keep the signing key private.

The installer leaves GRUB alone. After installing and test-booting the signed
kernel, verify both menu IDs in `/boot/grub/grub.cfg`. Restore
[99-ivmd-fallback.cfg](system/99-ivmd-fallback.cfg) under `/etc/default/grub.d/`
and [09_ivmd_fallback](system/09_ivmd_fallback) as an executable under
`/etc/grub.d/`. Keep the 10-second menu and both kernels installed.
Run `sudo update-grub` and `sudo grub-script-check /boot/grub/grub.cfg`.

If GRUB's failure flag survives startup, the next boot selects
`7.0.0-48-generic`. A hard freeze can still require a manual restart.
Select either kernel under **Advanced options for Ubuntu**.
