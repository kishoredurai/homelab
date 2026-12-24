# roles

Run in this order by `site.yml`. Variables are prefixed with the role name; defaults are in each role's `defaults/main.yml`.

- [access](access/) - SSH key + passwordless sudo
- [preflight](preflight/) - network checks
- [base](base/) - updates and host settings
- [firewall](firewall/) - ufw
