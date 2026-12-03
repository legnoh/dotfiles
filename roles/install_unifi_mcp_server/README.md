# install_unifi_mcp_server

Install Unifi MCP Server using uv (Python package manager) and configure it with Codex.

- [Unifi MCP Server - GitHub](https://github.com/enuno/unifi-mcp-server)

## Requirements

- uv must be installed (provided by the `install_python` role)
- 1Password CLI (`op`) must be installed and authenticated
- An item named "unifi-mcp-server(API key)" must exist in 1Password with the API key
- Codex must be installed
- Codex stores the API key in plaintext in `~/.codex/config.toml`; the role restricts the file permissions to the owner.

## Role Variables

None

## Dependencies

- install_1password (for 1Password CLI)
- install_chatgpt (for Codex binary)

## Manual TODO

None
