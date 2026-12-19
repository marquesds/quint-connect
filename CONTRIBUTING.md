# Contributing

Thank you for helping improve `quint_connect`.

## Development Setup

Install Elixir 1.19+, Erlang/OTP 28+, and the Quint CLI (latest `@informalsystems/quint` recommended; observation and Veil flags need 0.34+):

```bash
npm install --global @informalsystems/quint
mix deps.get
```

Veil integration tests skip themselves when Veil is not installed, or when `quint verify --help` does not list `--mbt`.

Run the standard checks before opening a pull request:

```bash
mix format --check-formatted
mix test --include quint
mix docs
mix hex.build
```

## Pull Requests

Keep pull requests focused on one logical change. Include:

- Context: what problem the change solves.
- Why this approach: important trade-offs or alternatives.
- Test plan: exact commands run and any manual Quint scenario exercised.

## AI Assistance Policy

If you used an AI tool to write or substantially modify code in a pull request, note it under an `AI Assistance` section in the PR description. Security-sensitive code must be human-authored or explicitly re-reviewed.

## Documentation

Update `README.md` or public module docs when user-facing behavior changes. Add an ADR only for architectural decisions with long-term blast radius.
