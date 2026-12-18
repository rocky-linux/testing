# testcase-mediacheck

This box will...

-   Download Rocky Linux ISOs, CHECKSUM files and official GPG Public Key
-   Verify all ISO checksums
-   Verify internal ISO md5 checksums
-   Where applicable (minimal and dvd1 ISO)...
  -   Mount ISOs locally as loopback filesystems to /media
  -   Run `dnf repoclosure` on the included repositories
  -   Analyze packages in included repositories for conflicts
  -   Unmount ISOs from /media
- Generate output logs


## Requirements

The machine used for testing must...

- have the following RPM packages installed (in EL8), `coreutils`, `curl`, `dnf`, `isomd5sum`, `python3`, `rpm` and `util-linux`
- have available disk space in the test directory to hold the ISO(s) to be tested.
- have a connection to the Internet and/or access to pre-downloaded ISOs

## Vagrant Box Addition (req'd as of 2026-12-31)

>NOTE: On September 17, 2026 HashiCorp [announced](https://www.hashicorp.com/en/blog/hcp-vagrant-deprecation-important-dates-and-migration-guidance) it was deprecating HCP Vagrant through a phased process that will conclude December 31, 2026 with the full shutdown of all HCP Vagrant features including the hosting of the public registry of boxes. That means the `Vagrantfile`s provided in this repository must be modified to support direct pull from Rocky Linux repositories in order to use this tooling to perform testing and validation. To support our communities continued use of this tooling to assist with testing of Rocky Linux releases we will update this repository as required to allow continued use of the `vagrant` CLI tools.

```bash
[rocky@localhost ~]$ vagrant box add --provider virtualbox --name rockylinux/9 ./rockylinux-9.json  
==> box: Loading metadata for box './rockylinux-9.json'
    box: URL: file:///var/tmp/rocky-linux-testing/qa-testcase-boxes/testcase-mediacheck/rockylinux-9.json
==> box: Adding box 'rockylinux/9' (v9.9.20261112) for provider: virtualbox (amd64)
    box: Downloading: https://dl.rockylinux.org/pub/rocky/9/images/x86_64/Rocky-9-Vagrant-Vbox-9.9-20261112.0.x86_64.vagrant.virtualbox.box
    box: Calculating and comparing box checksum...
==> box: Successfully added box 'rockylinux/9' (v9.9.20261112) for 'virtualbox (amd64)'!

-or-

[rocky@localhost ~]$ vagrant box add --provider libvirt --name rockylinux/9 ./rockylinux-9.json
==> box: Loading metadata for box './rockylinux-9.json'
    box: URL: file:///Volumes/Aura/Users/tcooper/boxes/rocky-linux/testing/rocky-linux-testing/qa-testcase-boxes/testcase-mediacheck/rockylinux-9.json
==> box: Adding box 'rockylinux/9' (v9.9.20261112) for provider: libvirt (amd64)
    box: Downloading: https://dl.rockylinux.org/pub/rocky/9/images/x86_64/Rocky-9-Vagrant-Libvirt-9.9-20261112.0.x86_64.vagrant.libvirt.box
    box: Calculating and comparing box checksum...
==> box: Successfully added box 'rockylinux/9' (v9.9.20261112) for 'libvirt (amd64)'!
```

```bash
[rocky@localhost ~]$ vagrant box list
rockylinux/9            (libvirt, 9.9.20261112, (amd64))
rockylinux/9            (virtualbox, 9.9.20261112, (amd64))
```

## Quick Start

The basic Vagrant sequence is simply (redacted content)...

```bash
[rocky@localhost ~]$ vagrant status
Current machine states:

default                   not created (virtualbox)

The environment has not yet been created. Run `vagrant up` to
create the environment. If a machine is not created, only the
default provider will be shown. So if a provider is not listed,
then the machine is not created for that environment.
```

```bash
[rocky@localhost ~]$ vagrant up
Bringing machine 'default' up with 'virtualbox' provider...
==> default: Importing base box 'rockylinux/9'...

Progress: 30%
Progress: 70%
Progress: 90%
==> default: Matching MAC address for NAT networking...
==> default: Checking if box 'rockylinux/9' version '9.9.20261112' is up to date...
==> default: Setting the name of the VM: testcase-mediacheck_default_1795917932121_84378
==> default: Fixed port collision for 22 => 2222. Now on port 2250.
==> default: Clearing any previously set network interfaces...
==> default: Preparing network interfaces based on configuration...
    default: Adapter 1: nat
==> default: Forwarding ports...
    default: 22 (guest) => 2250 (host) (adapter 1)
==> default: Running 'pre-boot' VM customizations...
==> default: Resized disk: old 10240 MB, req 51200 MB, new 51200 MB
==> default: You may need to resize the filesystem from within the guest.
==> default: Booting VM...
==> default: Waiting for machine to boot. This may take a few minutes...

...

==> default: Machine booted and ready!
==> default: Checking for guest additions in VM...

...

==> default: Rsyncing folder: /Volumes/Aura/Users/tcooper/boxes/rocky-linux/testing/rocky-linux-testing/qa-testcase-boxes/testcase-mediacheck/ => /vagrant
==> default: Running provisioner: Grow root partition (shell)...
    default: Running: script: Grow root partition
...

==> default: Running provisioner: Start Timestamp (shell)...
    default: Running: script: Start Timestamp
    default: Starting QA:Testcase-Mediacheck on Sun Nov 29 03:41:08 AM UTC 2026
==> default: Running provisioner: Install requirements (shell)...

...

==> default: Running provisioner: Prepare testing directories (shell)...

...

==> default: Running provisioner: Rocky 9.9 x86_64 boot ISO (shell)...
    default: Running: script: Rocky 9.9 x86_64 boot ISO
    default: 
    default: ================================================================================
    default: Derived URLs...
    default: 
    default: iso_url:              https://dl.rockylinux.org/pub/rocky/9.9/isos/x86_64/Rocky-9.9-x86_64-boot.iso
    default: iso_checksum_url:     https://dl.rockylinux.org/pub/rocky/9.9/isos/x86_64/CHECKSUM
    default: iso_checksum_sig_url: https://dl.rockylinux.org/pub/rocky/9.9/isos/x86_64/CHECKSUM.asc
    default: iso_key_url:          https://dl.rockylinux.org/pub/rocky/RPM-GPG-KEY-Rocky-9
    default: 

...

==> default: Running provisioner: Rocky 9.9 x86_64 minimal ISO (shell)...
    default: Running: script: Rocky 9.9 x86_64 minimal ISO
    default: 
    default: ================================================================================
    default: Derived URLs...
    default: 
    default: iso_url:              https://dl.rockylinux.org/pub/rocky/9.9/isos/x86_64/Rocky-9.9-x86_64-minimal.iso
    default: iso_checksum_url:     https://dl.rockylinux.org/pub/rocky/9.9/isos/x86_64/CHECKSUM
    default: iso_checksum_sig_url: https://dl.rockylinux.org/pub/rocky/9.9/isos/x86_64/CHECKSUM.asc
    default: iso_key_url:          https://dl.rockylinux.org/pub/rocky/RPM-GPG-KEY-Rocky-9
    default: 

...

==> default: Running provisioner: Rocky 9.9 x86_64 dvd ISO (shell)...
    default: Running: script: Rocky 9.9 x86_64 dvd ISO
    default: 
    default: ================================================================================
    default: Derived URLs...
    default: 
    default: iso_url:              https://dl.rockylinux.org/pub/rocky/9.9/isos/x86_64/Rocky-9.9-x86_64-dvd.iso
    default: iso_checksum_url:     https://dl.rockylinux.org/pub/rocky/9.9/isos/x86_64/CHECKSUM
    default: iso_checksum_sig_url: https://dl.rockylinux.org/pub/rocky/9.9/isos/x86_64/CHECKSUM.asc
    default: iso_key_url:          https://dl.rockylinux.org/pub/rocky/RPM-GPG-KEY-Rocky-9
    default: 

...

==> default: Running provisioner: End Timestamp (shell)...
    default: Running: script: End Timestamp
    default: Finished QA:Testcase-Mediacheck on Sun Nov 29 03:47:53 AM UTC 2026
```

## Copying `./output` from guest to host

>NOTE: When not using the virtualbox provider with a guest that has VirtualBox Guest Extensions installed you should archive and copy out the saved output files.

### Archive the results inside the guest

```bash
[vagrant@localhost vagrant]$ tar -cvzf ./rocky9u9.vagrant.testcase-mediacheck.output.$(date -I).tgz ./output/$(date -I)
./output/2026-11-29/
./output/2026-11-29/Rocky-9.9-x86_64-boot.iso.mediacheck.out
./output/2026-11-29/Rocky-9.9-x86_64-minimal.iso.mediacheck.out
./output/2026-11-29/Rocky-9.9-x86_64-minimal.iso.repoclosure.out
./output/2026-11-29/Rocky-9.9-x86_64-minimal.iso.package_file_conflicts.out
./output/2026-11-29/Rocky-9.9-x86_64-minimal.iso.insights.out
./output/2026-11-29/Rocky-9.9-x86_64-minimal.iso.rhsm.out
./output/2026-11-29/Rocky-9.9-x86_64-dvd.iso.mediacheck.out
./output/2026-11-29/Rocky-9.9-x86_64-dvd.iso.insights.out
./output/2026-11-29/Rocky-9.9-x86_64-dvd.iso.repoclosure.out
./output/2026-11-29/Rocky-9.9-x86_64-dvd.iso.package_file_conflicts.out
./output/2026-11-29/Rocky-9.9-x86_64-dvd.iso.rhsm.out
```

### Copy archive from guest into host

```bash
[rocky@localhost ~]$ vagrant scp default:/vagrant/rocky9u9.vagrant.testcase-mediacheck.output.2026-11-29.tgz ./
rocky9u9.vagrant.testcase-mediacheck.output.2026-11-29.tgz 

[rocky@localhost ~]$ tar -xvzf rocky9u9.vagrant.testcase-mediacheck.output.2026-11-29.tgz
x ./output/2026-11-29/
x ./output/2026-11-29/Rocky-9.9-x86_64-boot.iso.mediacheck.out
x ./output/2026-11-29/Rocky-9.9-x86_64-minimal.iso.mediacheck.out
x ./output/2026-11-29/Rocky-9.9-x86_64-minimal.iso.repoclosure.out
x ./output/2026-11-29/Rocky-9.9-x86_64-minimal.iso.package_file_conflicts.out
x ./output/2026-11-29/Rocky-9.9-x86_64-minimal.iso.insights.out
x ./output/2026-11-29/Rocky-9.9-x86_64-minimal.iso.rhsm.out
x ./output/2026-11-29/Rocky-9.9-x86_64-dvd.iso.mediacheck.out
x ./output/2026-11-29/Rocky-9.9-x86_64-dvd.iso.insights.out
x ./output/2026-11-29/Rocky-9.9-x86_64-dvd.iso.repoclosure.out
x ./output/2026-11-29/Rocky-9.9-x86_64-dvd.iso.package_file_conflicts.out
x ./output/2026-11-29/Rocky-9.9-x86_64-dvd.iso.rhsm.out
```

## Clean up...

```bash
[rocky@localhost ~]$ vagrant halt && vagrant destroy
==> default: Attempting graceful shutdown of VM...
    default: Are you sure you want to destroy the 'default' VM? [y/N] y
==> default: Destroying VM and associated drives...
```


## Examples

Vagrant and non-Vagrant examples of usage are show in the following locations in this repository...

- [Default Vagrant](examples/default_vagrant.md)
- [Alternate Arch Vagrant](examples/alternate_arch_vagrant.md)
- [Standalone System](examples/standalone_system.md)
- [Standalone ISOs from Rocky Linux Vault](examples/standalone_vault.md)
