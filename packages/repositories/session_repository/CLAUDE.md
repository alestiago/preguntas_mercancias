# session_repository

Keep identity and billing outside this package. Follow [ADR 0011](../../../docs/decisions/0011-layers-and-repositories.md). No Flutter imports in the repository. Shared preferences is only for the installation key. Never persist or log tokens, session cookies or replacement challenges.

Use a fake SessionClient to test the real repository. See [README.md](README.md) for lifecycle and verification.
