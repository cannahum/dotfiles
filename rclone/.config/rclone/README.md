mkdir -p ~/.config/rclone
gpg -o ~/.config/rclone/rclone.conf -d /path/to/rclone.conf.gpg
chmod 600 ~/.config/rclone/rclone.conf

# Google Drive mount (systemd user unit)
stow --no-folding --ignore='README\.md' --ignore='rclone\.conf\.gpg' rclone
systemctl --user daemon-reload
systemctl --user enable --now 'rclone@Google\x20Drive.service'
