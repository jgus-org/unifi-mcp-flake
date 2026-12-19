# unifi-mcp

A Nix flake that packages the UniFi Network MCP server from [sirkirby/unifi-mcp](https://github.com/sirkirby/unifi-mcp). The server lets an agent inspect and change a UniFi Network controller through its API.

## Outputs

`packages.unifi-network-mcp` and `packages.default` provide `bin/unifi-network-mcp` on `x86_64-linux`, `aarch64-linux`, and `aarch64-darwin`.

```sh
nix run .#unifi-network-mcp
```

The server speaks MCP over stdio. It has no command-line flags. It loads the bundled YAML configuration or the absolute file named by `CONFIG_PATH`, then applies environment overrides. `UNIFI_SETTINGS_FILE` can supply additional `UNIFI_` environment settings; the launching process's environment takes precedence.

## Configuration

Set `UNIFI_NETWORK_HOST` to the controller's host or IP. HTTPS is always used. The port defaults to 443 and can be changed with `UNIFI_NETWORK_PORT`.

Set `UNIFI_NETWORK_API_KEY` for the controller's API key. `UNIFI_API_KEY` is the fallback. The API key provides restricted read-only access. Session credentials require `UNIFI_NETWORK_USERNAME` and `UNIFI_NETWORK_PASSWORD`; credentials also accept `_FILE` and `_COMMAND` forms.

`UNIFI_NETWORK_SITE` defaults to `default`, with `UNIFI_SITE` as fallback. `UNIFI_NETWORK_READ_ONLY=true` denies mutations, with `UNIFI_READ_ONLY` as fallback. `UNIFI_TOOL_PERMISSION_MODE=confirm` requires `confirm=true` on mutations; `bypass` skips that confirmation without overriding read-only mode.

`UNIFI_TOOL_REGISTRATION_MODE=lazy` loads tools on demand. `eager` advertises all tools at connection time.

## TLS

The bundled default disables certificate verification. Set `UNIFI_NETWORK_VERIFY_SSL=true` to require a certificate that chains to a bundled CA and matches the host.

Set `UNIFI_NETWORK_SSL_FINGERPRINT` or `UNIFI_SSL_FINGERPRINT` to pin the leaf certificate's SHA-256 digest. Pinning checks certificate identity without checking the CA chain or hostname and takes precedence over `verify_ssl`.

For a self-signed certificate whose subject does not match the connection address, pinning is the only setting that checks identity.

## API key access

An API-key-only session refuses mutations and reads outside the controller's fixed inventory scope. It returns `This operation requires Network session authentication` for those requests. Other reads and all mutations require session credentials. The restriction applies to direct, batch, and `unifi_execute` calls.

Session credentials are required for the recent-event tools. An API-key-only connection does not start the websocket event listener.

An API key is scoped by the controller. Read-only mode and permission gates add server-side limits.

See [LICENSE.md](LICENSE.md) for licensing and copyright, and [NOTICE.md](NOTICE.md) for the terms of upstream and distributed artifacts.
