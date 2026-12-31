# roles

Run in this order by `site.yml`. Variables are prefixed with the role name; defaults are in each role's `defaults/main.yml`.

- [access](access/) - passwordless sudo
- [preflight](preflight/) - network checks
- [base](base/) - updates and host settings
- [firewall](firewall/) - ufw
- [beszel_agent](beszel_agent/) - Beszel monitoring agent (incl. S.M.A.R.T.)
- [health](health/) - smartd self-tests and data-disk check (alerted via Beszel)
