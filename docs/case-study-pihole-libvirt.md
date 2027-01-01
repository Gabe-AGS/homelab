# Pi-hole and libvirt fighting over dnsmasq

[Português](case-study-pihole-libvirt.pt-BR.md)

After I installed libvirt to run a few VMs, Cockpit's log filled up with errors from two services that had nothing to do with each other.

## The symptoms

```
libvirtd: internal error: Child process (... /usr/bin/dnsmasq --version) unexpected exit status 1
dnsmasq:  pihole-FTL is already running (PID 303477)!
dnsmasq:  Cannot open /etc/pihole/custom.list.tmp for writing ... Permission denied
dnsmasq:  Cannot open /etc/pihole/dnsmasq.conf.temp for writing ... Permission denied
```

Some messages were tagged `dnsmasq` but talked about `pihole-FTL`, and libvirt was failing on a simple `dnsmasq --version`.

## What was going on

Pi-hole's DNS engine (FTL) is built on dnsmasq, and on my install the `dnsmasq` command ends up running FTL. libvirt's network service (`virtnetworkd`) starts its own dnsmasq for the default NAT network of the VMs. So every time libvirt wanted a DHCP/DNS server for VMs, it was starting a second copy of Pi-hole. That copy ran as a different user, found the real Pi-hole already running, and failed writing Pi-hole's files. libvirt also didn't like the answer it got from `--version` and logged its own error.

## The fix

My VMs don't use libvirt's NAT network. They're connected with macvtap directly to the home network. So `virtnetworkd` had no job to do:

```bash
sudo systemctl stop virtnetworkd
sudo systemctl mask virtnetworkd
```

I also fixed the ownership of Pi-hole's log folder, which the failed runs had messed up:

```bash
sudo mkdir -p /var/log/pihole
sudo chown pihole:pihole /var/log/pihole
sudo systemctl restart pihole-FTL
```

The errors stopped and both Pi-hole and the VMs kept working.

## What I took from it

- When two unrelated services break at the same time, look for something they share. Here it was one binary.
- Check what a command actually is before trusting it (`ls -l $(which dnsmasq)`).
- Turn off services you don't use, especially ones that start other programs on their own.
