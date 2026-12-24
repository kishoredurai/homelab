# preflight

Read-only checks that stop the run early if the network isn't usable:

- default route exists, gateway answers ping
- DNS resolves `preflight_urls`
- each URL answers over HTTPS

Prints the server's IP, gateway and DNS.
