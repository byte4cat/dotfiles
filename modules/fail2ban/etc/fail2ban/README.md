`/etc` needs root, so `sync_dotfiles` skips this package. Install the jail
by hand from the repository root:

```sh
sudo install -m 644 modules/fail2ban/etc/fail2ban/jail.local /etc/fail2ban/jail.local
sudo systemctl restart fail2ban
```
