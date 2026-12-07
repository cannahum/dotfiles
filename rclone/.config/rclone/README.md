Set up with `bin/bootstrap rclone` (or `bin/bootstrap-rclone`). It:

1. links `~/.config/systemd/user/rclone@.service` (the Google Drive mount unit)
2. restores `~/.config/rclone/rclone.conf` from 1Password (the `rclone.conf`
   document in the `Dotfiles` vault) if it isn't there yet
3. enables `rclone@Google\x20Drive.service`, which mounts Drive at `~/GoogleDrive`

By hand, step 2 is:

    mkdir -p ~/.config/rclone
    op document get rclone.conf --vault Dotfiles --out-file ~/.config/rclone/rclone.conf
    chmod 600 ~/.config/rclone/rclone.conf

rclone refreshes the login token inside the live file, so the 1Password copy ages.
If Google ever rejects it: `rclone config reconnect "Google Drive":`. To refresh
the stored copy: `op document edit rclone.conf --vault Dotfiles ~/.config/rclone/rclone.conf`.
