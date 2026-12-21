# Linux Device to NAS Backup Tool

A small Bash wrapper around `rsync` for copying a local directory to a Linux NAS over SSH.

## Requirements

- Linux with Bash
- `rsync` installed locally
- SSH access to the NAS, configured with key authentication
- An existing destination directory on the NAS

## Setup

```sh
git clone https://github.com/Niko203-code/linux-nas-backup.git
cd linux-nas-backup
chmod +x install.sh git-backup.sh
./install.sh
```

The installer writes `backup.conf` with permissions restricted to your user. Do not commit this file; it may contain private host and path information. `backup.conf.example` is a template.

## Preview and run

```sh
./git-backup.sh
```

The script runs `rsync` in dry-run mode so you can inspect the planned transfers first. It does not copy files until you remove `--dry-run` from `RSYNC_ARGS` in `git-backup.sh`. Keep dry-run enabled until the source and destination are confirmed.

`DELETE_EXTRA` defaults to `no`. Setting it to `yes` adds `rsync --delete`, which removes files from the NAS destination when they are absent from the local source. Use that option only after reviewing a dry run. This tool is a file sync script, not a versioned backup system; keep another independent backup for important data.
