# The drives that kept disconnecting

[Português](case-study-psu.pt-BR.md)

This was the hardest problem I've had with the server, mostly because every test pointed at something different.

## What was happening

After the server had been on for a while, one of the drives would just drop out, like someone had pulled the cable. Whatever was using that drive broke until I rebooted. It never happened right after booting, only after some time running.

Back then the server was still basically my dad's old PC, with its original power supply. It had the 120 GB SSD plus the 1 TB and 2 TB HDDs.

## What I tried

**SATA cable.** The obvious one, so I swapped it. It came back, and sometimes on a *different* drive.

**SATA ports.** I moved the drives around on the motherboard. Still happened, and once it was the SSD that dropped.

**Motherboard.** At that point I was pretty sure the SATA controller was dying and I was about to buy a new board.

**Power supply.** Before spending money on a motherboard I decided to try the PSU, since it was the oldest part in there and cheaper to replace. I put in an MSI MAG 650W and the problem was gone. Hasn't happened since.

## Why it was the PSU

The thing I should have noticed earlier: **the problem kept moving.** A bad cable or a dying disk keeps failing on the same device. When it jumps between drives, cables and ports, the problem is in something they all share. All the drives share two things, the motherboard and the power supply.

As far as I understand it, an old PSU with worn-out capacitors can't keep the 12V and 5V steady when there's load. HDDs pull 12V for the motor, and the voltage can dip for a moment. That's enough for a drive to reset, and Linux sees it as the drive disappearing. Whichever drive was on the weakest connector at that moment was the one that dropped. It also explains why it only happened after the server had been on for a while.

## What I'd do differently next time

- Check the kernel log right away: `journalctl -k | grep -iE 'ata[0-9]|reset|offline'` shows which drive reset and when
- Look at SMART with `smartctl -a /dev/sdX`. If `UDMA_CRC_Error_Count` keeps going up it's probably the cable. If the disk looks healthy but keeps resetting, look somewhere else
- If several devices fail, think about what they have in common instead of testing each one
- Test the cheapest shared part first

Old power supplies don't always die with smoke and a bang. Sometimes they just make everything else look broken.
